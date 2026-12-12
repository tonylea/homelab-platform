provider "onepassword" {
  service_account_token = var.op_service_account_token
}

data "onepassword_vault" "homelab" {
  name = "Homelab"
}

ephemeral "onepassword_item" "cloudflare_api_token" {
  vault = data.onepassword_vault.homelab.uuid
  title = "cloudflare-api-token"
}

provider "cloudflare" {
  api_token = ephemeral.onepassword_item.cloudflare_api_token.credential
}
