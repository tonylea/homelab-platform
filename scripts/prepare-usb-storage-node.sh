#!/usr/bin/env bash
set -euo pipefail

k3s_data_gib=32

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

grant_passwordless_sudo() {
  local login sudoers draft
  login=$(id -un)
  sudo -k
  if sudo -n true 2>/dev/null; then
    echo "$login already has passwordless sudo."
    return
  fi
  sudoers=/etc/sudoers.d/010_$login-nopasswd
  draft=$(mktemp)
  echo "$login ALL=(ALL) NOPASSWD:ALL" >"$draft"
  sudo visudo -cqf "$draft"
  sudo install -m 0440 -o root -g root "$draft" "$sudoers"
  rm "$draft"
  echo "$login has passwordless sudo."
}

prepare_node() {
  set -euo pipefail
  local k3s_data_gib=$1 storage name path size_gib
  local -a disks
  mapfile -t disks < <(usb_disks_other_than_root)

  case ${#disks[@]} in
    0)
      require_room_for_k3s_on_root "$k3s_data_gib"
      storage="No USB disk: k3s stays on /, and the node uses Longhorn volumes without storing any."
      ;;
    1)
      name=${disks[0]}
      path=$(stable_path "$name")
      size_gib=$(gib_of_disk "$name")
      ((size_gib > k3s_data_gib)) || fail "$path is ${size_gib} GiB: k3s alone takes ${k3s_data_gib} GiB."
      require_blank "$name" "$path"
      storage="USB disk $path (${size_gib} GiB) is blank: ${k3s_data_gib} GiB for k3s, the remaining $((size_gib - k3s_data_gib)) GiB for Longhorn."
      ;;
    *)
      fail "More than one USB disk (${disks[*]}): leave only the one for k3s and Longhorn attached."
      ;;
  esac

  grant_passwordless_sudo
  echo "$storage"
}

if (($# != 1)); then
  echo "usage: $0 <ssh host>" >&2
  exit 2
fi

ssh -t "$1" "$(declare -f fail disk_of_root usb_disks_other_than_root stable_path gib_of_disk require_blank require_room_for_k3s_on_root grant_passwordless_sudo prepare_node); prepare_node $k3s_data_gib"
