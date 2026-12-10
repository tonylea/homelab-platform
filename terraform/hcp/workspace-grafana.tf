resource "tfe_workspace" "grafana" {
  name              = "grafana"
  project_id        = data.tfe_project.homelab.id
  working_directory = "terraform/grafana"
  trigger_patterns  = ["/terraform/grafana/**/*"]
  terraform_version = "1.11.3"
  auto_apply        = true

  vcs_repo {
    identifier     = "tonylea/homelab"
    oauth_token_id = data.tfe_oauth_client.github.oauth_token_id
  }
}

resource "tfe_workspace_settings" "grafana" {
  workspace_id   = tfe_workspace.grafana.id
  execution_mode = "agent"
  agent_pool_id  = tfe_agent_pool.homelab.id
}

ephemeral "onepassword_item" "hcp_workspace_grafana_rw" {
  vault = data.onepassword_vault.homelab.uuid
  title = "1Password Service Account: hcp-workspace-grafana-rw"
}

resource "tfe_variable" "grafana_terraform_op_service_account_token" {
  workspace_id     = tfe_workspace.grafana.id
  key              = "op_service_account_token"
  category         = "terraform"
  sensitive        = true
  value_wo         = ephemeral.onepassword_item.hcp_workspace_grafana_rw.credential
  value_wo_version = 1
}
