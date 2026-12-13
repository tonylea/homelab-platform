module "organization" {
  source = "./modules/organization"

  workspace_names = toset(keys(local.workspaces))
  ssh_private_key = ephemeral.onepassword_item.homelab_platform_deploy_key.private_key_openssh
  workspace_service_account_tokens = {
    for name, item in ephemeral.onepassword_item.workspace_service_account : name => item.credential
  }
  terrakube_token = ephemeral.onepassword_item.terrakube_workspace_token.credential
}
