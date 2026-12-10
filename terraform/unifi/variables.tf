variable "op_service_account_token" {
  description = "1Password service account token this workspace reads its secrets with"
  type        = string
  sensitive   = true
  ephemeral   = true
}
