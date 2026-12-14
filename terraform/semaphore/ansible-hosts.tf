locals {
  ansible_host_names = toset(concat(
    module.k3s_cluster_hosts.short_names,
    module.homelab_mac_hosts.short_names,
    module.homelab_mac_vm_hosts.short_names,
  ))
}

ephemeral "onepassword_item" "ansible_host" {
  for_each = local.ansible_host_names

  vault = data.onepassword_vault.homelab.uuid
  title = "ansible-${each.key}"
}

locals {
  ansible_host_credentials = {
    for host, item in ephemeral.onepassword_item.ansible_host : host => {
      login           = item.username
      become_password = item.password
    }
  }
}
