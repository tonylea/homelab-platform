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
  hosts = ["node-a", "node-b"]
  host_credentials = {
    "node-a" = {
      login           = "example-user-a"
      become_password = "unused-a"
    }
    "node-b" = {
      login           = "example-user-b"
      become_password = "unused-b"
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
        "LOGIN_NODE_A",
        "BECOME_PASSWORD_NODE_A",
        "LOGIN_NODE_B",
        "BECOME_PASSWORD_NODE_B",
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
    hosts = ["node-a", "node-c"]
  }

  expect_failures = [var.host_credentials]
}

run "a_repeated_host_is_rejected" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  variables {
    hosts = ["node-a", "node-a"]
  }

  expect_failures = [var.hosts]
}

run "extra_variables_join_the_cluster_details" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  variables {
    extra_variables = {
      example_person = "example-person"
    }
  }

  assert {
    condition = (
      toset(keys(semaphoreui_project_environment.play.variables))
      == toset(["base_domain", "nfs_exports_kingston", "hosts_mac_mini", "example_person"])
    )
    error_message = "extra variables must be added beside the variables made from the cluster details"
  }
}

run "extra_environment_secrets_are_env_secrets_named_as_given" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  variables {
    environment_secret_names = ["EXAMPLE_PUBLIC_KEY"]
    environment_secret_values = {
      EXAMPLE_PUBLIC_KEY = "unused-key"
    }
  }

  assert {
    condition = (
      toset([for secret in semaphoreui_project_environment.play.secrets : secret.name])
      == toset(["LOGIN_NODE_A", "BECOME_PASSWORD_NODE_A", "LOGIN_NODE_B", "BECOME_PASSWORD_NODE_B", "EXAMPLE_PUBLIC_KEY"])
    )
    error_message = "an extra environment secret must be added beside each host's login and sudo password"
  }

  assert {
    condition     = alltrue([for secret in semaphoreui_project_environment.play.secrets : secret.type == "env"])
    error_message = "every secret, the extra ones too, must be of type env"
  }
}

run "an_extra_environment_secret_without_a_value_is_rejected" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  variables {
    environment_secret_names = ["EXAMPLE_PUBLIC_KEY"]
  }

  expect_failures = [var.environment_secret_values]
}
