ephemeral "onepassword_item" "homelab_platform_deploy_key" {
  vault = data.onepassword_vault.homelab.uuid
  title = "homelab-platform-deploy-key"
}

ephemeral "onepassword_item" "category_repo_deploy_key" {
  for_each = local.category_repos

  vault = data.onepassword_vault.homelab.uuid
  title = "${each.key}-deploy-key"
}

ephemeral "onepassword_item" "workspace_service_account" {
  for_each = local.workspaces

  vault = data.onepassword_vault.homelab.uuid
  title = "1Password Service Account: ${each.value.service_account}"
}

ephemeral "onepassword_item" "terrakube_workspace_token" {
  vault = data.onepassword_vault.homelab.uuid
  title = "terrakube-workspace-token"
}
