resource "terrakube_organization" "homelab" {
  name           = local.organization_name
  execution_mode = "remote"
}

resource "terrakube_team" "admin" {
  organization_id = terrakube_organization.homelab.id
  name            = local.admin_team_name
  role            = "admin"
}

resource "terrakube_organization_template" "plan_approve_apply" {
  organization_id = terrakube_organization.homelab.id
  name            = local.template_name
  description     = local.template_description
  version         = local.template_version
  content         = local.template_content
}
