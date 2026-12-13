locals {
  claude_service_account_name = "claude"
  claude_token_item_title     = "grafana-claude-token"
}

resource "grafana_service_account" "claude" {
  name = local.claude_service_account_name
  role = "Viewer"
}

resource "grafana_service_account_token" "claude" {
  name               = "claude"
  service_account_id = grafana_service_account.claude.id
}

resource "onepassword_item" "grafana_claude_token" {
  vault    = data.onepassword_vault.homelab.uuid
  title    = local.claude_token_item_title
  category = "password"
  password = grafana_service_account_token.claude.key
}
