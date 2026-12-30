locals {
  organization_name = "homelab"
  admin_team_name   = "TERRAKUBE_ADMIN"

  template_name        = "Plan, approve and apply"
  template_version     = "1.0.0"
  template_description = "Terraform plan, then wait for TERRAKUBE_ADMIN approval, then apply"
  template_content     = file("${path.module}/templates/plan-approve-apply.yaml")

  ssh_key_name = "homelab-platform"

  repository_owner  = "tonylea"
  branch            = "main"
  terraform_version = "1.11.3"

  # Terrakube's apply step runs the saved plan with no Terraform variables, and an ephemeral
  # variable is never saved in a plan, so only an ENV variable reaches both plan and apply.
  op_service_account_token_key         = "TF_VAR_op_service_account_token"
  op_service_account_token_description = "1Password service account token this workspace reads its secrets with"
  terrakube_endpoint                   = "http://terrakube-api-service.terrakube:8080"
  terrakube_endpoint_description       = "Terrakube API the terrakube provider talks to"
  terrakube_token_description          = "Terrakube API token the terrakube provider authenticates with"

  ssh_ids_by_repository_name = merge(
    { (local.ssh_key_name) = terrakube_ssh.homelab_platform.id },
    { for repo, key in terrakube_ssh.category_repo : repo => key.id },
  )

  template_steps = yamldecode(local.template_content).flow
  template_steps_of_type = {
    for type in distinct([for step in local.template_steps : step.type]) :
    type => [for step in local.template_steps : step if step.type == type]
  }
}
