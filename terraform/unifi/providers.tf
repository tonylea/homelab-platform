provider "onepassword" {
  service_account_token = var.op_service_account_token
}

data "onepassword_vault" "homelab" {
  name = "Homelab"
}

ephemeral "onepassword_item" "unifi_terraform_key" {
  vault = data.onepassword_vault.homelab.uuid
  title = "unifi-terraform-key"
}

provider "unifi" {
  api_url        = "https://${local.cluster_values["unifi-gateway"]}"
  api_key        = ephemeral.onepassword_item.unifi_terraform_key.credential
  allow_insecure = true
}
