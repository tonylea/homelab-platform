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
  description = "1Password vault that receives the read deploy key"
  type        = string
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
