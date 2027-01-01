resource "github_repository" "homebrew_tap" {
  name        = "homebrew-tap"
  description = "Homebrew formulae for installing and updating this account's command-line tools"
  visibility  = "public"

  auto_init = true

  allow_squash_merge     = false
  allow_merge_commit     = true
  allow_rebase_merge     = true
  delete_branch_on_merge = true

  lifecycle {
    ignore_changes = [auto_init]
  }
}

resource "github_repository_vulnerability_alerts" "homebrew_tap" {
  repository = github_repository.homebrew_tap.name
  enabled    = true
}

resource "tls_private_key" "homebrew_tap_release" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "homebrew_tap_release" {
  repository = github_repository.homebrew_tap.name
  title      = "release"
  key        = tls_private_key.homebrew_tap_release.public_key_openssh
  read_only  = false
}

resource "github_actions_secret" "homebrew_tap_release_key" {
  repository  = github_repository.homebrew_tap.name
  secret_name = "RELEASE_DEPLOY_KEY"
  value       = tls_private_key.homebrew_tap_release.private_key_openssh
}

resource "tls_private_key" "formula_release" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "formula_release" {
  repository = github_repository.homebrew_tap.name
  title      = "${var.formula_source_repository} release"
  key        = tls_private_key.formula_release.public_key_openssh
  read_only  = false
}

resource "github_actions_secret" "formula_release_key" {
  repository  = var.formula_source_repository
  secret_name = "HOMEBREW_TAP_DEPLOY_KEY"
  value       = tls_private_key.formula_release.private_key_openssh
}

resource "github_repository_ruleset" "homebrew_tap_main" {
  name        = "main"
  repository  = github_repository.homebrew_tap.name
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
