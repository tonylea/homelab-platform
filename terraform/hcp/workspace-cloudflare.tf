resource "tfe_workspace" "cloudflare" {
  name              = "cloudflare"
  project_id        = data.tfe_project.homelab.id
  working_directory = "terraform/cloudflare"
  trigger_patterns  = ["/terraform/cloudflare/**/*"]
  terraform_version = "1.11.3"
  auto_apply        = true

  vcs_repo {
    identifier     = "tonylea/homelab"
    oauth_token_id = data.tfe_oauth_client.github.oauth_token_id
  }
}

ephemeral "onepassword_item" "hcp_workspace_cloudflare_rw" {
  vault = data.onepassword_vault.homelab.uuid
  title = "1Password Service Account: hcp-workspace-cloudflare-rw"
}

resource "tfe_variable" "cloudflare_terraform_op_service_account_token" {
  workspace_id     = tfe_workspace.cloudflare.id
  key              = "op_service_account_token"
  category         = "terraform"
  sensitive        = true
  value_wo         = ephemeral.onepassword_item.hcp_workspace_cloudflare_rw.credential
  value_wo_version = 1
}
