provider "onepassword" {
  service_account_token = var.op_service_account_token
}

data "onepassword_vault" "homelab" {
  name = "Homelab"
}

ephemeral "onepassword_item" "github_pat" {
  vault = data.onepassword_vault.homelab.uuid
  title = "github-pat"
}

provider "github" {
  owner = "tonylea"
  token = ephemeral.onepassword_item.github_pat.credential
}
