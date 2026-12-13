data "grafana_service_account" "existing_claude" {
  name = local.claude_service_account_name
}

data "onepassword_item" "existing_claude_token" {
  vault = data.onepassword_vault.homelab.uuid
  title = local.claude_token_item_title
}

import {
  to = grafana_service_account.claude
  id = data.grafana_service_account.existing_claude.id
}

import {
  to = onepassword_item.grafana_claude_token
  id = data.onepassword_item.existing_claude_token.id
}
