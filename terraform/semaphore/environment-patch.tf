locals {
  patch_environment_hosts = concat(
    module.k3s_cluster_hosts.short_names,
    module.homelab_mac_hosts.short_names,
  )
}

module "patch_environment" {
  source = "./modules/play-environment"

  project_id     = semaphoreui_project.homelab.id
  name           = "patch"
  cluster_values = local.cluster_values
  hosts          = local.patch_environment_hosts

  host_credentials = {
    for host in local.patch_environment_hosts : host => local.ansible_host_credentials[host]
  }
}
