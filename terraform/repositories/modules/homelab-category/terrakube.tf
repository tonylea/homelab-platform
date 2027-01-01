resource "terrakube_ssh" "repository" {
  count = local.has_workspaces ? 1 : 0

  organization_id = var.organization_id
  name            = var.name
  ssh_type        = "ed25519"
  private_key     = tls_private_key.read_only.private_key_openssh
}

data "terrakube_organization_template" "workspace" {
  for_each = local.template_names

  organization_id = var.organization_id
  name            = each.key
}

ephemeral "onepassword_item" "workspace_service_account" {
  for_each = var.workspaces

  vault = var.onepassword_vault_id
  title = "1Password Service Account: ${each.value.service_account}"
}

resource "terrakube_workspace_vcs" "workspace" {
  for_each = var.workspaces

  organization_id          = var.organization_id
  name                     = each.key
  repository               = module.repository.ssh_clone_url
  branch                   = each.value.branch
  folder                   = each.value.folder
  iac_type                 = "terraform"
  iac_version              = each.value.terraform_version
  execution_mode           = "remote"
  template_id              = data.terrakube_organization_template.workspace[each.value.template_name].id
  ssh_id                   = terrakube_ssh.repository[0].id
  require_approve_to_apply = each.value.require_approval
}

resource "terrakube_workspace_variable" "op_service_account_token" {
  for_each = var.workspaces

  organization_id = var.organization_id
  workspace_id    = terrakube_workspace_vcs.workspace[each.key].id
  key             = local.op_service_account_token_key
  description     = local.op_service_account_token_description
  category        = "ENV"
  sensitive       = true
  hcl             = false
  # Terrakube's apply step runs the saved plan with no Terraform variables, and an ephemeral
  # variable is never saved in a plan, so only an ENV variable reaches both plan and apply.
  value_wo         = ephemeral.onepassword_item.workspace_service_account[each.key].credential
  value_wo_version = each.value.service_account_token_version
}
