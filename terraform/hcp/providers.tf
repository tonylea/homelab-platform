provider "onepassword" {
  service_account_token = var.op_service_account_token
}

data "onepassword_vault" "homelab" {
  name = "Homelab"
}

ephemeral "onepassword_item" "hcp_terraform_token" {
  vault = data.onepassword_vault.homelab.uuid
  title = "hcp-terraform-token"
}

provider "tfe" {
  organization = "deadrobot"
  token        = ephemeral.onepassword_item.hcp_terraform_token.credential
}
