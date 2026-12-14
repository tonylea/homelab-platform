module "homelab_mac_hosts" {
  source = "./modules/inventory-group-hosts"

  inventory_yaml = data.github_repository_file.inventory.content
  group          = "homelab_mac"
}

module "homelab_mac_vm_hosts" {
  source = "./modules/inventory-group-hosts"

  inventory_yaml = data.github_repository_file.inventory.content
  group          = "homelab_mac_vm"
}

data "onepassword_item" "homelab_ssh_login" {
  vault = data.onepassword_vault.homelab.uuid
  title = "homelab-ssh-login"
}

ephemeral "onepassword_item" "homelab_ssh_key" {
  vault = data.onepassword_vault.homelab.uuid
  title = "homelab-ssh-key"
}

locals {
  homelab_mac_environment_hosts = concat(
    module.homelab_mac_hosts.short_names,
    module.homelab_mac_vm_hosts.short_names,
  )
}

module "homelab_mac_environment" {
  source = "./modules/play-environment"

  project_id     = semaphoreui_project.homelab.id
  name           = "homelab-mac"
  cluster_values = local.cluster_values
  hosts          = local.homelab_mac_environment_hosts

  host_credentials = {
    for host in local.homelab_mac_environment_hosts : host => local.ansible_host_credentials[host]
  }

  extra_variables = {
    personal_login = data.onepassword_item.homelab_ssh_login.username
  }

  environment_secret_names = ["ANSIBLE_SSH_PUBLIC_KEY", "PERSONAL_SSH_PUBLIC_KEY"]

  environment_secret_values = {
    ANSIBLE_SSH_PUBLIC_KEY  = ephemeral.onepassword_item.ansible_ssh_key.public_key
    PERSONAL_SSH_PUBLIC_KEY = ephemeral.onepassword_item.homelab_ssh_key.public_key
  }
}
