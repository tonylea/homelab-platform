resource "semaphoreui_project" "homelab" {
  name = "homelab"
}

resource "semaphoreui_project_key" "ansible" {
  project_id = semaphoreui_project.homelab.id
  name       = "ansible"

  ssh = {
    login                  = data.onepassword_item.homelab_ssh_login.username
    private_key_wo         = ephemeral.onepassword_item.homelab_ssh_key.private_key_openssh
    private_key_wo_version = 1
  }
}

resource "semaphoreui_project_environment" "empty" {
  project_id = semaphoreui_project.homelab.id
  name       = "empty"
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
  playbook       = "ansible/playbooks/cluster.yml"
  repository_id  = semaphoreui_project_repository.homelab_platform.id
  inventory_id   = semaphoreui_project_inventory.nodes.id
  environment_id = semaphoreui_project_environment.empty.id
}
