resource "tls_private_key" "homelab" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "homelab" {
  repository = "homelab"
  title      = "semaphore"
  key        = tls_private_key.homelab.public_key_openssh
  read_only  = true
}

resource "semaphoreui_project_key" "homelab" {
  project_id = semaphoreui_project.homelab.id
  name       = "homelab-deploy-key"

  ssh = {
    login       = "git"
    private_key = tls_private_key.homelab.private_key_openssh
  }
}

resource "semaphoreui_project_repository" "homelab" {
  project_id = semaphoreui_project.homelab.id
  name       = "homelab"
  url        = "git@github.com:tonylea/homelab.git"
  branch     = "main"
  ssh_key_id = semaphoreui_project_key.homelab.id
}
