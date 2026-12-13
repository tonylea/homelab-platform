resource "semaphoreui_project_key" "homelab_platform" {
  project_id = semaphoreui_project.homelab.id
  name       = "homelab-platform-deploy-key"

  ssh = {
    login                  = "git"
    private_key_wo         = ephemeral.onepassword_item.homelab_platform_deploy_key.private_key_openssh
    private_key_wo_version = 1
  }
}

resource "semaphoreui_project_repository" "homelab_platform" {
  project_id = semaphoreui_project.homelab.id
  name       = "homelab-platform"
  url        = "git@github.com:tonylea/homelab-platform.git"
  branch     = "main"
  ssh_key_id = semaphoreui_project_key.homelab_platform.id
}

moved {
  from = semaphoreui_project_key.homelab
  to   = semaphoreui_project_key.homelab_platform
}

moved {
  from = semaphoreui_project_repository.homelab
  to   = semaphoreui_project_repository.homelab_platform
}
