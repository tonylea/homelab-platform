locals {
  template_names = toset([for workspace in var.workspaces : workspace.template_name])

  has_workspaces = length(var.workspaces) > 0

  op_service_account_token_key         = "TF_VAR_op_service_account_token"
  op_service_account_token_description = "1Password service account token this workspace reads its secrets with"
}
