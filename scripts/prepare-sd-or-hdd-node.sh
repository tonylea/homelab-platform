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

require_blank() {
  local name=$1 path=$2 devices signatures
  devices=$(lsblk --noheadings --list --output NAME "/dev/$name" | wc -l)
  signatures=$(lsblk --nodeps --noheadings --output FSTYPE,PTTYPE "/dev/$name" | tr -d ' ')
  if ((devices > 1)) || [[ -n $signatures ]]; then
    fail "$path holds partitions or data. If nothing on it is wanted, wipe it with: sudo wipefs --all $path"
  fi
}

require_room_for_k3s_on_root() {
  local k3s_data_gib=$1 free_gib
  free_gib=$(df --output=avail --block-size=1G / | tail -n 1 | tr -d ' ')
  ((free_gib >= k3s_data_gib)) ||
    fail "No USB disk, and / has ${free_gib} GiB free: k3s needs ${k3s_data_gib} GiB. Attach a USB SSD for k3s and Longhorn."
}

check_storage() {
  set -euo pipefail
  local k3s_data_gib=$1 name path size_gib
  local -a disks
  mapfile -t disks < <(usb_disks_other_than_root)

  case ${#disks[@]} in
    0)
      require_room_for_k3s_on_root "$k3s_data_gib"
      echo "No USB disk: k3s stays on /, and the node uses Longhorn volumes without storing any."
      ;;
    1)
      name=${disks[0]}
      path=$(stable_path "$name")
      size_gib=$(gib_of_disk "$name")
      ((size_gib > k3s_data_gib)) || fail "$path is ${size_gib} GiB: k3s alone takes ${k3s_data_gib} GiB."
      require_blank "$name" "$path"
      echo "USB disk $path (${size_gib} GiB) is blank: ${k3s_data_gib} GiB for k3s, the remaining $((size_gib - k3s_data_gib)) GiB for Longhorn."
      ;;
    *)
      fail "More than one USB disk (${disks[*]}): leave only the one for k3s and Longhorn attached."
      ;;
  esac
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

check_storage_command="$(declare -f fail disk_of_root usb_disks_other_than_root stable_path gib_of_disk require_blank require_room_for_k3s_on_root check_storage); check_storage $k3s_data_gib"
storage=$(ssh "$host" bash -s <<<"$check_storage_command")
node_name=$(ssh "$host" hostname)
item=ansible-$node_name

ensure_credentials_item "$item"
login=$(op read "op://$vault/$item/username")
password_hash=$(op read "op://$vault/$item/password" | ssh "$host" openssl passwd -6 -stdin)
public_key=$(op read "op://$vault/$ansible_ssh_key_item/public key")

create_ansible_user_command="$(declare -f create_ansible_user); create_ansible_user $(printf '%q ' "$login" "$password_hash" "$public_key")"
ssh -t "$host" "$create_ansible_user_command"

echo "$login on $node_name has sudo with the password in $item, and logs in with $ansible_ssh_key_item."
echo "$storage"
