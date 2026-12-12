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

ephemeral "onepassword_item" "semaphore_api_token" {
  vault = data.onepassword_vault.homelab.uuid
  title = "semaphore-api-token"
}

ephemeral "onepassword_item" "pagerduty_terraform_token" {
  vault = data.onepassword_vault.homelab.uuid
  title = "pagerduty-terraform-token"
}

ephemeral "onepassword_item" "homelab_ssh_key" {
  vault = data.onepassword_vault.homelab.uuid
  title = "homelab-ssh-key"
}

data "onepassword_item" "homelab_ssh_key_login" {
  vault = data.onepassword_vault.homelab.uuid
  title = "homelab-ssh-key"
}

provider "github" {
  owner = "tonylea"
  token = ephemeral.onepassword_item.github_pat.credential
}

provider "semaphoreui" {
  api_base_url = "http://semaphore.semaphore.svc:3000/api"
  api_token    = ephemeral.onepassword_item.semaphore_api_token.credential
}
