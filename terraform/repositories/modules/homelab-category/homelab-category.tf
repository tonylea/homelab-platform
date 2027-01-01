module "repository" {
  source = "../repository"

  name                = var.name
  description         = var.description
  template_repository = var.template_repository
}

resource "tls_private_key" "read_only" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "read_only" {
  repository = module.repository.name
  title      = "read-only"
  key        = tls_private_key.read_only.public_key_openssh
  read_only  = true
}

resource "onepassword_item" "read_only_deploy_key" {
  vault    = var.onepassword_vault_id
  title    = "${var.name}-deploy-key"
  category = "password"
  password = tls_private_key.read_only.private_key_openssh
}

resource "github_actions_secret" "domains" {
  repository  = module.repository.name
  secret_name = "DOMAINS"
  value       = "${var.base_domain} ${var.infra_domain}"
}
