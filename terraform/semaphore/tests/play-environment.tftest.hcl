provider "semaphoreui" {
  api_base_url = "https://semaphore.example.invalid/api"
  api_token    = "unused"
}

variables {
  project_id = 7
  name       = "example-play"
  cluster_values = {
    "base-domain"          = "example.invalid"
    "nfs-exports-kingston" = "192.0.2.10:/export"
    "hosts-mac-mini"       = "192.0.2.20"
  }
  hosts = ["k3s-node-01", "k3s-node-vm-01"]
  host_credentials = {
    "k3s-node-01" = {
      login           = "example-user-01"
      become_password = "unused-01"
    }
    "k3s-node-vm-01" = {
      login           = "example-user-vm-01"
      become_password = "unused-vm-01"
    }
  }
}

run "environment_is_named_and_placed_in_the_given_project" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  assert {
    condition = (
      semaphoreui_project_environment.play.name == "example-play"
      && semaphoreui_project_environment.play.project_id == 7
    )
    error_message = "the environment must take its name and project from its inputs"
  }
}

run "variables_are_named_after_the_field_labels_in_snake_case" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  assert {
    condition = (
      toset(keys(semaphoreui_project_environment.play.variables))
      == toset(["base_domain", "nfs_exports_kingston", "hosts_mac_mini"])
    )
    error_message = "every cluster value must become a variable named after its label with dashes turned into underscores"
  }

  assert {
    condition     = semaphoreui_project_environment.play.variables["nfs_exports_kingston"] == "192.0.2.10:/export"
    error_message = "a variable must carry the value of its field"
  }
}

run "each_host_gets_a_login_and_a_password_env_secret_named_after_it" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  assert {
    condition = (
      toset([for secret in semaphoreui_project_environment.play.secrets : secret.name])
      == toset([
        "LOGIN_K3S_NODE_01",
        "BECOME_PASSWORD_K3S_NODE_01",
        "LOGIN_K3S_NODE_VM_01",
        "BECOME_PASSWORD_K3S_NODE_VM_01",
      ])
    )
    error_message = "each host must get LOGIN_ and BECOME_PASSWORD_ secrets followed by its upper-cased name with dashes turned into underscores"
  }

  assert {
    condition     = alltrue([for secret in semaphoreui_project_environment.play.secrets : secret.type == "env"])
    error_message = "every secret must be of type env so the password stays off the command line"
  }

  assert {
    condition     = alltrue([for secret in semaphoreui_project_environment.play.secrets : secret.value_wo_version == 1])
    error_message = "every secret must be written at version 1"
  }
}

run "a_host_without_credentials_is_rejected" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  variables {
    hosts = ["k3s-node-01", "k3s-node-02"]
  }

  expect_failures = [var.host_credentials]
}

run "a_repeated_host_is_rejected" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  variables {
    hosts = ["k3s-node-01", "k3s-node-01"]
  }

  expect_failures = [var.hosts]
}
