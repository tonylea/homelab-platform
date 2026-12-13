locals {
  cluster_hosts = [
    "k3s-node-01",
    "k3s-node-02",
    "k3s-node-03",
    "k3s-node-04",
    "k3s-node-06",
    "k3s-node-07",
    "k3s-node-08",
    "k3s-node-09",
    "k3s-node-vm-01",
  ]
}

ephemeral "onepassword_item" "ansible_host" {
  for_each = toset(local.cluster_hosts)

  vault = data.onepassword_vault.homelab.uuid
  title = "ansible-${each.key}"
}

module "cluster_environment" {
  source = "./modules/play-environment"

  project_id     = semaphoreui_project.homelab.id
  name           = "cluster"
  cluster_values = local.cluster_values
  hosts          = local.cluster_hosts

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
