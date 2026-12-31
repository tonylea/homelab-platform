resource "semaphoreui_project" "homelab" {
  name = "homelab"
}

resource "semaphoreui_project_key" "ansible" {
  project_id = semaphoreui_project.homelab.id
  name       = "ansible"

  ssh = {
    private_key_wo         = ephemeral.onepassword_item.ansible_ssh_key.private_key_openssh
    private_key_wo_version = 2
  }
}

resource "semaphoreui_project_inventory" "nodes" {
  project_id = semaphoreui_project.homelab.id
  name       = "nodes"
  ssh_key_id = semaphoreui_project_key.ansible.id

  file = {
    path          = "hosts.yml"
    repository_id = semaphoreui_project_repository.homelab_inventory.id
  }
}

module "manual_runs_only_hosts" {
  source = "./modules/inventory-group-hosts"

  inventory_yaml = data.github_repository_file.inventory.content
  group          = local.manual_runs_only_group
}

locals {
  manual_runs_only_group = "manual_runs_only"
}

resource "semaphoreui_project_template" "k3s_cluster" {
  project_id     = semaphoreui_project.homelab.id
  name           = "k3s-cluster"
  playbook       = "ansible/playbooks/k3s-cluster/k3s-cluster.yml"
  arguments      = ["--limit", "k3s_cluster:!${local.manual_runs_only_group}"]
  repository_id  = semaphoreui_project_repository.homelab_platform.id
  inventory_id   = semaphoreui_project_inventory.nodes.id
  environment_id = module.k3s_cluster_environment.id

  lifecycle {
    precondition {
      condition     = length(module.manual_runs_only_hosts.short_names) > 0
      error_message = "Ansible ignores an excluded group that is missing or empty, so the run would include its hosts"
    }
  }
}

moved {
  from = semaphoreui_project_template.cluster
  to   = semaphoreui_project_template.k3s_cluster
}

resource "semaphoreui_project_template" "homelab_mac" {
  project_id     = semaphoreui_project.homelab.id
  name           = "homelab-mac"
  playbook       = "ansible/playbooks/homelab-mac/homelab-mac.yml"
  arguments      = ["--limit", "homelab_mac"]
  repository_id  = semaphoreui_project_repository.homelab_platform.id
  inventory_id   = semaphoreui_project_inventory.nodes.id
  environment_id = module.homelab_mac_environment.id
}

resource "semaphoreui_project_template" "media" {
  project_id     = semaphoreui_project.homelab.id
  name           = "media"
  playbook       = "ansible/playbooks/media/media.yml"
  arguments      = ["--limit", "media_shares,homelab_mac", "--check", "--diff"]
  repository_id  = semaphoreui_project_repository.homelab_platform.id
  inventory_id   = semaphoreui_project_inventory.nodes.id
  environment_id = module.media_environment.id
}
