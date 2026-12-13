locals {
  seeded_organization_id = "74dbf60a-f69b-49e3-9210-4a86d0cb2514"
  seeded_workspace_id    = "703dadd1-eaa2-496e-8d0d-fa5ca4261aa8"
}

import {
  to = module.organization.terrakube_organization.homelab
  id = local.seeded_organization_id
}

import {
  to = module.organization.terrakube_team.admin
  id = "${local.seeded_organization_id},8c734495-6b4c-4d97-a812-b06d7471ce7c"
}

import {
  to = module.organization.terrakube_organization_template.plan_approve_apply
  id = "${local.seeded_organization_id},946a0064-7edd-4071-8eab-e9805df8acea"
}

import {
  to = module.organization.terrakube_ssh.homelab_platform
  id = "${local.seeded_organization_id},60f2640c-f81d-42c1-84a0-44904bb16f1b"
}

import {
  to = module.organization.terrakube_workspace_vcs.workspace["terrakube"]
  id = "${local.seeded_organization_id},${local.seeded_workspace_id}"
}

import {
  to = module.organization.terrakube_workspace_variable.terrakube_endpoint
  id = "${local.seeded_organization_id},${local.seeded_workspace_id},ba34e0ce-d797-455b-bdcf-722d7d07eaa6"
}

import {
  to = module.organization.terrakube_workspace_variable.terrakube_token
  id = "${local.seeded_organization_id},${local.seeded_workspace_id},d6888d75-a62d-47c8-8674-4d3302a0a5b6"
}

import {
  to = module.organization.terrakube_workspace_variable.op_service_account_token["terrakube"]
  id = "${local.seeded_organization_id},${local.seeded_workspace_id},e9f0c9b8-cf42-4a57-9658-4ce744216996"
}
