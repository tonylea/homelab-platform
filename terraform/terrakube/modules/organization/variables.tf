variable "workspace_names" {
  description = "Names of the workspaces to create, each running the folder /terraform/<name> of the repository"
  type        = set(string)

  validation {
    condition     = contains(var.workspace_names, "terrakube")
    error_message = "the terrakube workspace must be among the workspaces, since it runs this module"
  }
}

variable "workspace_service_account_tokens" {
  description = "1Password service account token of each workspace, by workspace name"
  type        = map(string)
  sensitive   = true
  ephemeral   = true
}

variable "ssh_private_key" {
  description = "OpenSSH private key Terrakube clones the repository with"
  type        = string
  sensitive   = true
  ephemeral   = true
}

variable "terrakube_token" {
  description = "Terrakube API token the terrakube workspace's provider authenticates with"
  type        = string
  sensitive   = true
  ephemeral   = true
}
