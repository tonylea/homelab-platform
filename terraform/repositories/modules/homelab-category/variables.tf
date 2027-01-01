variable "name" {
  description = "Name of the category repository"
  type        = string
}

variable "description" {
  description = "One-line description of the category repository"
  type        = string
}

variable "template_repository" {
  description = "Repository of this account that a category repository is created from"
  type        = string
}

variable "onepassword_vault_id" {
  description = "1Password vault that receives the read deploy key and holds the workspaces' service accounts"
  type        = string
}

variable "organization_id" {
  description = "Terrakube organisation the repository's workspaces belong to"
  type        = string
}

variable "workspaces" {
  description = "Terrakube workspaces that run a folder of the repository, by workspace name"
  type = map(object({
    folder                        = optional(string, "/terraform")
    branch                        = optional(string, "main")
    terraform_version             = optional(string, "1.11.3")
    service_account               = optional(string, "hcp-workspace-unifi-ro")
    service_account_token_version = optional(number, 1)
    template_name                 = optional(string, "Plan, approve and apply")
    require_approval              = optional(bool, true)
  }))
  default = {}
}

variable "base_domain" {
  description = "Base domain the repository's leak check looks for"
  type        = string
  sensitive   = true
  nullable    = false

  validation {
    condition     = trimspace(var.base_domain) != ""
    error_message = "base_domain must not be empty, or the leak check would not look for it"
  }
}

variable "infra_domain" {
  description = "Infrastructure domain the repository's leak check looks for"
  type        = string
  sensitive   = true
  nullable    = false

  validation {
    condition     = trimspace(var.infra_domain) != ""
    error_message = "infra_domain must not be empty, or the leak check would not look for it"
  }
}
