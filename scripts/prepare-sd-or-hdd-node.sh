#!/usr/bin/env bash
set -euo pipefail

k3s_data_gib=32
vault=Homelab
new_ansible_login=ansible
ansible_ssh_key_item=ansible-ssh-key

fail() {
  echo "$1" >&2
  exit 1
}

disk_of_root() {
  lsblk --noheadings --output PKNAME "$(findmnt --noheadings --output SOURCE /)"
}

usb_disks_other_than_root() {
  local root_disk
  root_disk=$(disk_of_root)
  lsblk --nodeps --noheadings --output NAME,TRAN |
    awk -v root="$root_disk" '$2 == "usb" && $1 != root { print $1 }'
}

stable_path() {
  local name=$1 path
  path=$(find /dev/disk/by-id -lname "*/$name" ! -name 'usb-*' | sort | sed -n 1p)
  if [[ -z $path ]]; then
    path=$(find /dev/disk/by-id -lname "*/$name" | sort | sed -n 1p)
  fi
  [[ -n $path ]] || fail "/dev/$name has no /dev/disk/by-id link"
  echo "$path"
}

gib_of_disk() {
  echo $(($(lsblk --nodeps --noheadings --bytes --output SIZE "/dev/$1") / 1024 ** 3))
}

is_blank() {
  local name=$1 devices signatures
  devices=$(lsblk --noheadings --list --output NAME "/dev/$name" | wc -l)
  signatures=$(lsblk --nodeps --noheadings --output FSTYPE,PTTYPE "/dev/$name" | tr -d ' ')
  ((devices == 1)) && [[ -z $signatures ]]
}

require_unmounted() {
  local name=$1 path=$2 mounts
  mounts=$(lsblk --noheadings --list --output MOUNTPOINTS "/dev/$name" | sed '/^$/d' | paste -sd ' ' -)
  [[ -z $mounts ]] || fail "$path is in use, mounted at $mounts: unmount it first."
}

warn_if_little_room_for_k3s_on_root() {
  local k3s_data_gib=$1 free_gib
  free_gib=$(df --output=avail --block-size=1G / | tail -n 1 | tr -d ' ')
  if ((free_gib < k3s_data_gib)); then
    echo "Warning: / has ${free_gib} GiB free for k3s, under the ${k3s_data_gib} GiB a USB disk would give it." >&2
  fi
}

usb_disk_report() {
  set -euo pipefail
  local k3s_data_gib=$1 name path size_gib
  local -a disks
  mapfile -t disks < <(usb_disks_other_than_root)

  case ${#disks[@]} in
    0)
      warn_if_little_room_for_k3s_on_root "$k3s_data_gib"
      echo none
      ;;
    1)
      name=${disks[0]}
      path=$(stable_path "$name")
      size_gib=$(gib_of_disk "$name")
      ((size_gib > k3s_data_gib)) || fail "$path is ${size_gib} GiB: k3s alone takes ${k3s_data_gib} GiB."
      require_unmounted "$name" "$path"
      if is_blank "$name"; then
        echo "$name $path $size_gib blank"
      else
        lsblk --output NAME,SIZE,FSTYPE,LABEL,PARTLABEL "/dev/$name" >&2
        echo "$name $path $size_gib used"
      fi
      ;;
    *)
      fail "More than one USB disk (${disks[*]}): leave only the one for k3s and Longhorn attached."
      ;;
  esac
}

wipe_disk() {
  set -euo pipefail
  local disk=/dev/$1
  local -a partitions
  mapfile -t partitions < <(lsblk --noheadings --list --output PATH,TYPE "$disk" | awk '$2 == "part" { print $1 }')
  if ((${#partitions[@]} > 0)); then
    sudo wipefs --all --quiet "${partitions[@]}"
  fi
  sudo wipefs --all --quiet "$disk"
  sudo blockdev --rereadpt "$disk"
  sudo udevadm settle
}

partition_and_format_disk() {
  set -euo pipefail
  local disk=/dev/$1 k3s_data_gib=$2 partition_label
  printf '%s\n' 'label: gpt' "size=${k3s_data_gib}GiB, name=k3s" 'name=longhorn' | sudo sfdisk --quiet "$disk"
  sudo udevadm settle
  for partition_label in k3s longhorn; do
    sudo mkfs.ext4 -F -q -L "$partition_label" "/dev/disk/by-partlabel/$partition_label"
  done
}

show_disk_layout() {
  lsblk --output NAME,SIZE,FSTYPE,LABEL,PARTLABEL "/dev/$1"
}

create_ansible_user() {
  set -euo pipefail
  local login=$1 password_hash=$2 public_key=$3 home
  if ! getent passwd "$login" >/dev/null; then
    sudo useradd --create-home --shell /bin/bash "$login"
  fi
  sudo usermod --password "$password_hash" --append --groups sudo "$login"
  home=$(getent passwd "$login" | cut -d: -f6)
  sudo install -d -m 0700 -o "$login" -g "$login" "$home/.ssh"
  echo "$public_key" | sudo install -m 0600 -o "$login" -g "$login" /dev/stdin "$home/.ssh/authorized_keys"
}

install_python3_apt() {
  set -euo pipefail
  sudo apt-get update
  sudo apt-get install -y python3-apt
}

report_usb_disk() {
  local host=$1
  ssh "$host" bash -s <<<"$(declare -f fail disk_of_root usb_disks_other_than_root stable_path gib_of_disk is_blank require_unmounted warn_if_little_room_for_k3s_on_root usb_disk_report); usb_disk_report $k3s_data_gib"
}

confirm_wipe() {
  local path=$1 answer
  read -r -p "Everything on $path above will be erased for k3s and Longhorn. Type wipe to go on: " answer </dev/tty
  [[ $answer == wipe ]] || fail "Left $path untouched."
}

ensure_credentials_item() {
  local item=$1
  if op item get "$item" --vault "$vault" >/dev/null 2>&1; then
    echo "1Password item $item already exists in $vault: using its login and password." >&2
    return
  fi
  op item create --category login --vault "$vault" --title "$item" \
    --generate-password='letters,digits,32' "username=$new_ansible_login" >/dev/null
  echo "Created 1Password item $item in $vault." >&2
}

if (($# != 1)); then
  echo "usage: $0 <ssh host>" >&2
  exit 2
fi
host=$1

report=$(report_usb_disk "$host")
read -r disk_name disk_path disk_gib disk_state <<<"$report"
disk_setup_call=""
if [[ ${disk_state:-} == used ]]; then
  confirm_wipe "$disk_path"
  disk_setup_call="wipe_disk $disk_name; "
fi
if [[ $disk_name != none ]]; then
  disk_setup_call+="partition_and_format_disk $disk_name $k3s_data_gib; "
fi

node_name=$(ssh "$host" hostname)
item=ansible-$node_name
ensure_credentials_item "$item"
login=$(op read "op://$vault/$item/username")
password_hash=$(op read "op://$vault/$item/password" | ssh "$host" openssl passwd -6 -stdin)
public_key=$(op read "op://$vault/$ansible_ssh_key_item/public key")

node_setup_command="$(declare -f wipe_disk partition_and_format_disk create_ansible_user install_python3_apt); ${disk_setup_call}create_ansible_user $(printf '%q ' "$login" "$password_hash" "$public_key"); install_python3_apt"
ssh -t "$host" "$node_setup_command"

echo "$login on $node_name has sudo with the password in $item, and logs in with $ansible_ssh_key_item."
if [[ $disk_name == none ]]; then
  echo "No USB disk: k3s stays on /, and the node uses Longhorn volumes without storing any."
else
  echo "USB disk $disk_path (${disk_gib} GiB): ${k3s_data_gib} GiB ext4 for k3s, the remaining space ext4 for Longhorn."
  ssh "$host" bash -s <<<"$(declare -f show_disk_layout); show_disk_layout $disk_name"
fi
