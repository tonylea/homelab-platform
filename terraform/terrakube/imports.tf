data "onepassword_item" "cluster_values" {
  vault = data.onepassword_vault.homelab.uuid
  title = "cluster-values"
}

locals {
  cluster_values = merge([
    for section in data.onepassword_item.cluster_values.section : {
      for field in section.field : field.label => field.value
    }
  ]...)

  seeded_organization_name = "homelab"
  seeded_template_name     = "Plan, approve and apply"
  seeded_ssh_key_name      = "homelab-platform"
  seeded_workspace_name    = "terrakube"
  seeded_admin_team_id     = local.cluster_values["terrakube-admin-team-id"]
  seeded_variable_locations = {
    terrakube_endpoint = { key = "TERRAKUBE_ENDPOINT", category = "ENV" }
    terrakube_token    = { key = "TERRAKUBE_TOKEN", category = "ENV" }
    op_service_account = { key = "TF_VAR_op_service_account_token", category = "ENV" }
  }
}

data "terrakube_organization" "seeded" {
  name = local.seeded_organization_name
}

data "terrakube_organization_template" "seeded" {
  organization_id = data.terrakube_organization.seeded.id
  name            = local.seeded_template_name
}

data "terrakube_ssh" "seeded" {
  organization_id = data.terrakube_organization.seeded.id
  name            = local.seeded_ssh_key_name
}

data "terrakube_workspace" "seeded" {
  organization = local.seeded_organization_name
  name         = local.seeded_workspace_name
}

data "terrakube_workspace_variable" "seeded" {
  for_each = local.seeded_variable_locations

  organization_id = data.terrakube_organization.seeded.id
  workspace_id    = data.terrakube_workspace.seeded.id
  key             = each.value.key
  category        = each.value.category
}

import {
  to = module.organization.terrakube_organization.homelab
  id = data.terrakube_organization.seeded.id
}

import {
  to = module.organization.terrakube_team.admin
  id = "${data.terrakube_organization.seeded.id},${local.seeded_admin_team_id}"
}

import {
  to = module.organization.terrakube_organization_template.plan_approve_apply
  id = "${data.terrakube_organization.seeded.id},${data.terrakube_organization_template.seeded.id}"
}

import {
  to = module.organization.terrakube_ssh.homelab_platform
  id = "${data.terrakube_organization.seeded.id},${data.terrakube_ssh.seeded.id}"
}

import {
  to = module.organization.terrakube_workspace_vcs.workspace["terrakube"]
  id = "${data.terrakube_organization.seeded.id},${data.terrakube_workspace.seeded.id}"
}

import {
  to = module.organization.terrakube_workspace_variable.terrakube_endpoint
  id = "${data.terrakube_organization.seeded.id},${data.terrakube_workspace.seeded.id},${data.terrakube_workspace_variable.seeded["terrakube_endpoint"].id}"
}

import {
  to = module.organization.terrakube_workspace_variable.terrakube_token
  id = "${data.terrakube_organization.seeded.id},${data.terrakube_workspace.seeded.id},${data.terrakube_workspace_variable.seeded["terrakube_token"].id}"
}

import {
  to = module.organization.terrakube_workspace_variable.op_service_account_token["terrakube"]
  id = "${data.terrakube_organization.seeded.id},${data.terrakube_workspace.seeded.id},${data.terrakube_workspace_variable.seeded["op_service_account"].id}"
}
