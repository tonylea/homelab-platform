data "github_repository_file" "inventory" {
  provider = github.inventory_reader

  repository = "homelab-inventory"
  branch     = "main"
  file       = "hosts.yml"
}

module "cluster_hosts" {
  source = "./modules/inventory-group-hosts"

  inventory_yaml = data.github_repository_file.inventory.content
  group          = "k3s_cluster"
}

ephemeral "onepassword_item" "ansible_host" {
  for_each = toset(module.cluster_hosts.short_names)

  vault = data.onepassword_vault.homelab.uuid
  title = "ansible-${each.key}"
}

module "cluster_environment" {
  source = "./modules/play-environment"

  project_id     = semaphoreui_project.homelab.id
  name           = "cluster"
  cluster_values = local.cluster_values
  hosts          = module.cluster_hosts.short_names

  host_credentials = {
    for host, item in ephemeral.onepassword_item.ansible_host : host => {
      login           = item.username
      become_password = item.password
    }
  }
}

moved {
  from = semaphoreui_project_environment.empty
  to   = module.cluster_environment.semaphoreui_project_environment.play
}
