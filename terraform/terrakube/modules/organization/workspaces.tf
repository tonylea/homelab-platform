resource "terrakube_workspace_vcs" "workspace" {
  for_each = var.workspaces

  organization_id          = terrakube_organization.homelab.id
  name                     = each.key
  repository               = "git@github.com:${local.repository_owner}/${each.value.repository_name}.git"
  branch                   = local.branch
  folder                   = "/terraform/${each.value.folder_name}"
  iac_type                 = "terraform"
  iac_version              = local.terraform_version
  execution_mode           = "remote"
  template_id              = terrakube_organization_template.plan_approve_apply.id
  ssh_id                   = local.ssh_ids_by_repository_name[each.value.repository_name]
  require_approve_to_apply = true
}

resource "terrakube_workspace_variable" "op_service_account_token" {
  for_each = var.workspaces

  organization_id  = terrakube_organization.homelab.id
  workspace_id     = terrakube_workspace_vcs.workspace[each.key].id
  key              = local.op_service_account_token_key
  description      = local.op_service_account_token_description
  category         = "ENV"
  sensitive        = true
  hcl              = false
  value_wo         = var.workspace_service_account_tokens[each.key]
  value_wo_version = 1
}

resource "terrakube_workspace_variable" "terrakube_endpoint" {
  organization_id  = terrakube_organization.homelab.id
  workspace_id     = terrakube_workspace_vcs.workspace["terrakube"].id
  key              = "TERRAKUBE_ENDPOINT"
  description      = local.terrakube_endpoint_description
  category         = "ENV"
  sensitive        = true
  hcl              = false
  value_wo         = local.terrakube_endpoint
  value_wo_version = 1
}

resource "terrakube_workspace_variable" "terrakube_token" {
  organization_id  = terrakube_organization.homelab.id
  workspace_id     = terrakube_workspace_vcs.workspace["terrakube"].id
  key              = "TERRAKUBE_TOKEN"
  description      = local.terrakube_token_description
  category         = "ENV"
  sensitive        = true
  hcl              = false
  value_wo         = var.terrakube_token
  value_wo_version = 1
}
