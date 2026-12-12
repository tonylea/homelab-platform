resource "semaphoreui_project" "homelab" {
  name = "homelab"
}

resource "semaphoreui_project_key" "ansible" {
  project_id = semaphoreui_project.homelab.id
  name       = "ansible"

  ssh = {
    login                  = data.onepassword_item.homelab_ssh_key_login.section_map["ssh"].field_map["username"].value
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
  repository_id  = semaphoreui_project_repository.homelab.id
  inventory_id   = semaphoreui_project_inventory.nodes.id
  environment_id = semaphoreui_project_environment.empty.id
}

resource "semaphoreui_project_key" "none" {
  project_id = semaphoreui_project.homelab.id
  name       = "none"
  none       = {}
}

resource "semaphoreui_project_inventory" "terraform_default" {
  project_id = semaphoreui_project.homelab.id
  name       = "terraform-default"
  ssh_key_id = semaphoreui_project_key.none.id

  terraform_workspace = {
    workspace = "default"
  }
}

resource "semaphoreui_project_environment" "pagerduty" {
  project_id = semaphoreui_project.homelab.id
  name       = "pagerduty"

  secrets = [
    {
      name             = "PAGERDUTY_TOKEN"
      type             = "env"
      value_wo         = ephemeral.onepassword_item.pagerduty_terraform_token.credential
      value_wo_version = 2
    },
  ]
}

resource "semaphoreui_project_template" "pagerduty" {
  project_id     = semaphoreui_project.homelab.id
  name           = "pagerduty"
  app            = "terraform"
  playbook       = "terraform/pagerduty"
  repository_id  = semaphoreui_project_repository.homelab.id
  inventory_id   = semaphoreui_project_inventory.terraform_default.id
  environment_id = semaphoreui_project_environment.pagerduty.id
}
