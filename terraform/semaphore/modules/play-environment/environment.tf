locals {
  variable_names = {
    for label in keys(var.cluster_values) : label => replace(label, "-", "_")
  }

  host_suffixes = {
    for host in var.hosts : host => upper(replace(host, "-", "_"))
  }

  host_secrets = {
    for host in var.hosts : host => [
      {
        name  = "LOGIN_${local.host_suffixes[host]}"
        value = var.host_credentials[host].login
      },
      {
        name  = "BECOME_PASSWORD_${local.host_suffixes[host]}"
        value = var.host_credentials[host].become_password
      },
    ]
  }
}

resource "semaphoreui_project_environment" "play" {
  project_id = var.project_id
  name       = var.name

  variables = {
    for label, value in var.cluster_values : local.variable_names[label] => value
  }

  secrets = [
    for secret in flatten(values(local.host_secrets)) : {
      type             = "env"
      name             = secret.name
      value_wo         = secret.value
      value_wo_version = 1
    }
  ]
}
