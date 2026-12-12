import {
  to = tfe_workspace.github
  id = "deadrobot/github"
}

resource "tfe_workspace" "github" {
  name              = "github"
  project_id        = data.tfe_project.homelab.id
  working_directory = "terraform/github"
  trigger_patterns  = ["/terraform/github/**/*"]
  terraform_version = "1.11.3"
  auto_apply        = true

  vcs_repo {
    identifier     = "tonylea/homelab"
    oauth_token_id = data.tfe_oauth_client.github.oauth_token_id
  }
}

ephemeral "onepassword_item" "hcp_workspace_github_rw" {
  vault = data.onepassword_vault.homelab.uuid
  title = "1Password Service Account: hcp-workspace-github-rw"
}

resource "tfe_variable" "github_terraform_op_service_account_token" {
  workspace_id     = tfe_workspace.github.id
  key              = "op_service_account_token"
  category         = "terraform"
  sensitive        = true
  value_wo         = ephemeral.onepassword_item.hcp_workspace_github_rw.credential
  value_wo_version = 1
}
