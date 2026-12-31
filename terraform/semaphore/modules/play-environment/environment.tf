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

  extra_secrets = [
    for name in var.environment_secret_names : {
      name  = name
      value = var.environment_secret_values[name]
    }
  ]

  secrets_in_list_order = concat(flatten(values(local.host_secrets)), local.extra_secrets)

  secret_name_versions = {
    for secret in local.secrets_in_list_order : secret.name => parseint(substr(sha256(secret.name), 0, 12), 16)
  }
}

resource "semaphoreui_project_environment" "play" {
  project_id = var.project_id
  name       = var.name

  variables = merge(
    { for label, value in var.cluster_values : local.variable_names[label] => value },
    var.extra_variables,
  )

  secrets = [
    for secret in local.secrets_in_list_order : {
      type             = "env"
      name             = secret.name
      value_wo         = secret.value
      value_wo_version = local.secret_name_versions[secret.name]
    }
  ]
}
