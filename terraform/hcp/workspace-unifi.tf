resource "tfe_workspace" "unifi" {
  name              = "unifi"
  project_id        = data.tfe_project.homelab.id
  working_directory = "terraform/unifi"
  trigger_patterns  = ["/terraform/unifi/**/*"]
  terraform_version = "1.11.3"
  auto_apply        = false

  vcs_repo {
    identifier     = "tonylea/homelab"
    oauth_token_id = data.tfe_oauth_client.github.oauth_token_id
  }
}

resource "tfe_workspace_settings" "unifi" {
  workspace_id   = tfe_workspace.unifi.id
  execution_mode = "agent"
  agent_pool_id  = tfe_agent_pool.homelab.id
}

ephemeral "onepassword_item" "hcp_workspace_unifi_ro" {
  vault = data.onepassword_vault.homelab.uuid
  title = "1Password Service Account: hcp-workspace-unifi-ro"
}

resource "tfe_variable" "unifi_terraform_op_service_account_token" {
  workspace_id     = tfe_workspace.unifi.id
  key              = "op_service_account_token"
  category         = "terraform"
  sensitive        = true
  value_wo         = ephemeral.onepassword_item.hcp_workspace_unifi_ro.credential
  value_wo_version = 1
}
