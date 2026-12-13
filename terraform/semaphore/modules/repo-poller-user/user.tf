resource "semaphoreui_user" "repo_poller" {
  username            = var.username
  name                = var.username
  email               = "${var.username}@example.invalid"
  admin               = false
  password_wo         = var.password
  password_wo_version = 1
}

resource "semaphoreui_project_user" "repo_poller" {
  project_id = var.project_id
  user_id    = semaphoreui_user.repo_poller.id
  role       = "task_runner"
}
