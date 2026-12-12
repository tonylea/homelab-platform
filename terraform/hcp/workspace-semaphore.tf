resource "tfe_workspace" "semaphore" {
  name              = "semaphore"
  project_id        = data.tfe_project.homelab.id
  working_directory = "terraform/semaphore"
  trigger_patterns  = ["/terraform/semaphore/**/*"]
  terraform_version = "1.11.3"
  auto_apply        = true

  vcs_repo {
    identifier     = "tonylea/homelab"
    oauth_token_id = data.tfe_oauth_client.github.oauth_token_id
  }
}

resource "tfe_workspace_settings" "semaphore" {
  workspace_id   = tfe_workspace.semaphore.id
  execution_mode = "agent"
  agent_pool_id  = tfe_agent_pool.homelab.id
}

ephemeral "onepassword_item" "hcp_workspace_semaphore_ro" {
  vault = data.onepassword_vault.homelab.uuid
  title = "1Password Service Account: hcp-workspace-semaphore-ro"
}

resource "tfe_variable" "semaphore_terraform_op_service_account_token" {
  workspace_id     = tfe_workspace.semaphore.id
  key              = "op_service_account_token"
  category         = "terraform"
  sensitive        = true
  value_wo         = ephemeral.onepassword_item.hcp_workspace_semaphore_ro.credential
  value_wo_version = 1
}
