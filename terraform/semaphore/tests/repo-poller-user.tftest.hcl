provider "semaphoreui" {
  api_base_url = "https://semaphore.example.invalid/api"
  api_token    = "unused"
}

variables {
  project_id = 7
  username   = "example-poller"
  password   = "unused"
}

run "repo_poller_is_a_non_admin_task_runner_in_the_given_project" {
  command = plan

  module {
    source = "./modules/repo-poller-user"
  }

  assert {
    condition     = semaphoreui_user.repo_poller.admin == false
    error_message = "the poller user must not be an admin"
  }

  assert {
    condition = (
      semaphoreui_user.repo_poller.username == "example-poller"
      && semaphoreui_user.repo_poller.name == "example-poller"
      && semaphoreui_user.repo_poller.email == "example-poller@example.invalid"
    )
    error_message = "the poller user must use the username as its name and as the email local part"
  }

  assert {
    condition     = semaphoreui_user.repo_poller.password_wo_version == 1
    error_message = "the poller password must be written at version 1"
  }

  assert {
    condition     = semaphoreui_project_user.repo_poller.role == "task_runner"
    error_message = "the poller must hold the task_runner role"
  }

  assert {
    condition     = semaphoreui_project_user.repo_poller.project_id == 7
    error_message = "the poller role must be in the project it is given"
  }
}
