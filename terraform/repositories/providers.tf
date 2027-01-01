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

ephemeral "onepassword_item" "terrakube_workspace_token" {
  vault = data.onepassword_vault.homelab.uuid
  title = "terrakube-workspace-token"
}

provider "terrakube" {
  endpoint = "http://terrakube-api-service.terrakube:8080"
  token    = ephemeral.onepassword_item.terrakube_workspace_token.credential
}

data "terrakube_organization" "homelab" {
  name = "homelab"
}
