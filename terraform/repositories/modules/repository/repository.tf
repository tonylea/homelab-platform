resource "github_repository" "repository" {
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

resource "github_repository_vulnerability_alerts" "repository" {
  repository = github_repository.repository.name
  enabled    = true
}

resource "tls_private_key" "release" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "release" {
  repository = github_repository.repository.name
  title      = "release"
  key        = tls_private_key.release.public_key_openssh
  read_only  = false
}

resource "github_actions_secret" "release_deploy_key" {
  repository  = github_repository.repository.name
  secret_name = "RELEASE_DEPLOY_KEY"
  value       = tls_private_key.release.private_key_openssh
}

resource "github_repository_ruleset" "main" {
  name        = "main"
  repository  = github_repository.repository.name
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
