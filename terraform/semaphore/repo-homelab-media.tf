ephemeral "onepassword_item" "homelab_media_deploy_key" {
  vault = data.onepassword_vault.homelab.uuid
  title = "homelab-media-deploy-key"
}

resource "semaphoreui_project_key" "homelab_media" {
  project_id = semaphoreui_project.homelab.id
  name       = "homelab-media-deploy-key"

  ssh = {
    login                  = "git"
    private_key_wo         = ephemeral.onepassword_item.homelab_media_deploy_key.password
    private_key_wo_version = 1
  }
}

resource "semaphoreui_project_repository" "homelab_media" {
  project_id = semaphoreui_project.homelab.id
  name       = "homelab-media"
  url        = "git@github.com:tonylea/homelab-media.git"
  branch     = "main"
  ssh_key_id = semaphoreui_project_key.homelab_media.id
}
