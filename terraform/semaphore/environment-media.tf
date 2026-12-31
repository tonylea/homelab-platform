module "media_shares_hosts" {
  source = "./modules/inventory-group-hosts"

  inventory_yaml = data.github_repository_file.inventory.content
  group          = "media_shares"
}

locals {
  media_environment_hosts = concat(
    module.media_shares_hosts.short_names,
    module.homelab_mac_hosts.short_names,
  )
}

module "media_environment" {
  source = "./modules/play-environment"

  project_id     = semaphoreui_project.homelab.id
  name           = "media"
  cluster_values = local.cluster_values
  hosts          = local.media_environment_hosts

  host_credentials = {
    for host in local.media_environment_hosts : host => local.ansible_host_credentials[host]
  }
}
