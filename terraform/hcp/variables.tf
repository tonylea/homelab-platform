variable "op_service_account_token" {
  description = "1Password service account token of the hcp workspace itself, set by hand"
  type        = string
  sensitive   = true
  ephemeral   = true
}
