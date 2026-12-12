resource "tls_private_key" "homelab_inventory" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "homelab_inventory" {
  repository = "homelab-inventory"
  title      = "semaphore"
  key        = tls_private_key.homelab_inventory.public_key_openssh
  read_only  = true
}

resource "semaphoreui_project_key" "homelab_inventory" {
  project_id = semaphoreui_project.homelab.id
  name       = "homelab-inventory-deploy-key"

  ssh = {
    login       = "git"
    private_key = tls_private_key.homelab_inventory.private_key_openssh
  }
}

resource "semaphoreui_project_repository" "homelab_inventory" {
  project_id = semaphoreui_project.homelab.id
  name       = "homelab-inventory"
  url        = "git@github.com:tonylea/homelab-inventory.git"
  branch     = "main"
  ssh_key_id = semaphoreui_project_key.homelab_inventory.id
}
