module "repo_poller_user" {
  source = "./modules/repo-poller-user"

  project_id = semaphoreui_project.homelab.id
  username   = data.onepassword_item.repo_poller_semaphore_login.username
  password   = ephemeral.onepassword_item.repo_poller_semaphore_login.password
}
