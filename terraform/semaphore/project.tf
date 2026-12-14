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

resource "semaphoreui_project_template" "cluster" {
  project_id     = semaphoreui_project.homelab.id
  name           = "cluster"
  playbook       = "ansible/playbooks/cluster/cluster.yml"
  arguments      = ["--limit", "k3s_cluster"]
  repository_id  = semaphoreui_project_repository.homelab_platform.id
  inventory_id   = semaphoreui_project_inventory.nodes.id
  environment_id = module.cluster_environment.id
}
