resource "github_repository" "category" {
  name        = var.name
  description = var.description
  visibility  = "public"

  template {
    owner      = "tonylea"
    repository = var.template_repository
  }

  allow_squash_merge     = false
  allow_merge_commit     = true
  allow_rebase_merge     = true
  delete_branch_on_merge = true
}

resource "github_repository_vulnerability_alerts" "category" {
  repository = github_repository.category.name
  enabled    = true
}

resource "tls_private_key" "argocd_and_terrakube" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "argocd_and_terrakube" {
  repository = github_repository.category.name
  title      = "argocd-and-terrakube"
  key        = tls_private_key.argocd_and_terrakube.public_key_openssh
  read_only  = true
}

resource "onepassword_item" "argocd_and_terrakube_deploy_key" {
  vault    = var.onepassword_vault_id
  title    = "${var.name}-deploy-key"
  category = "password"
  password = tls_private_key.argocd_and_terrakube.private_key_openssh
}

resource "tls_private_key" "release" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "release" {
  repository = github_repository.category.name
  title      = "release"
  key        = tls_private_key.release.public_key_openssh
  read_only  = false
}

resource "github_actions_secret" "release_deploy_key" {
  repository  = github_repository.category.name
  secret_name = "RELEASE_DEPLOY_KEY"
  value       = tls_private_key.release.private_key_openssh
}

resource "github_actions_secret" "domains" {
  repository  = github_repository.category.name
  secret_name = "DOMAINS"
  value       = "${var.base_domain} ${var.infra_domain}"
}

resource "github_repository_ruleset" "main" {
  name        = "main"
  repository  = github_repository.category.name
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/heads/main"]
      exclude = []
    }
  }

  bypass_actors {
    actor_type  = "DeployKey"
    bypass_mode = "always"
  }

  rules {
    deletion         = true
    non_fast_forward = true

    pull_request {
      required_approving_review_count = 0
      allowed_merge_methods           = ["merge", "rebase"]
    }

    required_status_checks {
      required_check {
        context = "linting"
      }
      required_check {
        context = "testing"
      }
    }
  }
}
