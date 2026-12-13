locals {
  organization_name = "homelab"
  admin_team_name   = "TERRAKUBE_ADMIN"

  template_name        = "Plan, approve and apply"
  template_version     = "1.0.0"
  template_description = "Terraform plan, then wait for TERRAKUBE_ADMIN approval, then apply"
  template_content     = file("${path.module}/templates/plan-approve-apply.yaml")

  ssh_key_name = "homelab-platform"

  repository        = "git@github.com:tonylea/homelab-platform.git"
  branch            = "main"
  terraform_version = "1.11.3"

  op_service_account_token_description = "1Password service account token this workspace reads its secrets with"
  terrakube_endpoint                   = "http://terrakube-api-service.terrakube:8080"
  terrakube_endpoint_description       = "Terrakube API the terrakube provider talks to"
  terrakube_token_description          = "Terrakube API token the terrakube provider authenticates with"

  template_steps = yamldecode(local.template_content).flow
  template_steps_of_type = {
    for type in distinct([for step in local.template_steps : step.type]) :
    type => [for step in local.template_steps : step if step.type == type]
  }
}
