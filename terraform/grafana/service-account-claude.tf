resource "grafana_service_account" "claude" {
  name = "claude"
  role = "Viewer"
}

resource "grafana_service_account_token" "claude" {
  name               = "claude"
  service_account_id = grafana_service_account.claude.id
}

resource "onepassword_item" "grafana_claude_token" {
  vault    = data.onepassword_vault.homelab.uuid
  title    = "grafana-claude-token"
  category = "password"
  password = grafana_service_account_token.claude.key
}
