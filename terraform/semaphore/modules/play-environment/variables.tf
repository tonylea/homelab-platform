variable "project_id" {
  description = "Semaphore project the environment belongs to"
  type        = number
}

variable "name" {
  description = "Name of the environment"
  type        = string
}

variable "cluster_values" {
  description = "Cluster details by field label; each becomes a variable named with its dashes turned into underscores"
  type        = map(string)
}

variable "hosts" {
  description = "Hosts the play reaches; each gets LOGIN_<HOST> and BECOME_PASSWORD_<HOST> secrets"
  type        = list(string)

  validation {
    condition     = length(var.hosts) == length(distinct(var.hosts))
    error_message = "hosts must not repeat a host"
  }
}

variable "host_credentials" {
  description = "Login and sudo password of each host, by host name, written to Semaphore and never stored in state"
  type = map(object({
    login           = string
    become_password = string
  }))
  sensitive = true
  ephemeral = true

  validation {
    condition     = alltrue([for host in var.hosts : contains(keys(var.host_credentials), host)])
    error_message = "host_credentials must hold a login and a sudo password for every host"
  }
}

variable "extra_variables" {
  description = "Variables added beside the cluster details, by name"
  type        = map(string)
  default     = {}
}

variable "environment_secret_names" {
  description = "Names of the extra environment variables the play gets as secrets"
  type        = list(string)
  default     = []

  validation {
    condition     = length(var.environment_secret_names) == length(distinct(var.environment_secret_names))
    error_message = "environment_secret_names must not repeat a name"
  }
}

variable "environment_secret_values" {
  description = "Value of each extra environment secret, by name, written to Semaphore and never stored in state"
  type        = map(string)
  sensitive   = true
  ephemeral   = true
  default     = {}

  validation {
    condition     = alltrue([for name in var.environment_secret_names : contains(keys(var.environment_secret_values), name)])
    error_message = "environment_secret_values must hold a value for every name in environment_secret_names"
  }
}
