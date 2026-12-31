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

}

run "each_secret_version_is_derived_from_its_name_so_a_renamed_list_position_resends_its_value" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  assert {
    condition = alltrue([
      for secret in semaphoreui_project_environment.play.secrets :
      secret.value_wo_version == parseint(substr(sha256(secret.name), 0, 12), 16)
    ])
    error_message = "every secret's version must be the number derived from a hash of its name"
  }

  assert {
    condition     = alltrue([for secret in semaphoreui_project_environment.play.secrets : secret.value_wo_version != 1])
    error_message = "no secret may keep the old fixed version 1, or the first apply would not rewrite its value"
  }
}

run "inserting_a_host_gives_shifted_positions_the_versions_of_their_new_names" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  variables {
    hosts = ["node-a", "node-ab", "node-b"]
    host_credentials = {
      "node-a" = {
        login           = "example-user-a"
        become_password = "unused-a"
      }
      "node-ab" = {
        login           = "example-user-ab"
        become_password = "unused-ab"
      }
      "node-b" = {
        login           = "example-user-b"
        become_password = "unused-b"
      }
    }
  }

  assert {
    condition = (
      [for secret in semaphoreui_project_environment.play.secrets : secret.name]
      == ["LOGIN_NODE_A", "BECOME_PASSWORD_NODE_A", "LOGIN_NODE_AB", "BECOME_PASSWORD_NODE_AB", "LOGIN_NODE_B", "BECOME_PASSWORD_NODE_B"]
    )
    error_message = "the inserted host must sit in the middle of the list so later positions shift"
  }

  assert {
    condition = alltrue([
      for secret in semaphoreui_project_environment.play.secrets :
      secret.value_wo_version == parseint(substr(sha256(secret.name), 0, 12), 16)
    ])
    error_message = "every position, shifted ones included, must carry the version of the name now at that position"
  }

  assert {
    condition = (
      semaphoreui_project_environment.play.secrets[4].value_wo_version
      != semaphoreui_project_environment.play.secrets[2].value_wo_version
    )
    error_message = "a position that now holds a different name must not keep the version of the name it held before"
  }
}

run "a_name_keeps_the_same_version_wherever_it_sits_in_the_list" {
  command = plan

  module {
    source = "./modules/play-environment"
  }

  variables {
    hosts = ["node-b", "node-a"]
  }

  assert {
    condition = (
      { for secret in semaphoreui_project_environment.play.secrets : secret.name => secret.value_wo_version }
      == {
        LOGIN_NODE_A           = parseint(substr(sha256("LOGIN_NODE_A"), 0, 12), 16)
        BECOME_PASSWORD_NODE_A = parseint(substr(sha256("BECOME_PASSWORD_NODE_A"), 0, 12), 16)
        LOGIN_NODE_B           = parseint(substr(sha256("LOGIN_NODE_B"), 0, 12), 16)
        BECOME_PASSWORD_NODE_B = parseint(substr(sha256("BECOME_PASSWORD_NODE_B"), 0, 12), 16)
      }
    )
    error_message = "a secret's version must depend on its name only, not on its position or on the other hosts"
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
