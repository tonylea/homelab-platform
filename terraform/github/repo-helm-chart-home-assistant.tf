resource "github_repository" "helm_chart_home_assistant" {
  name        = "helm-chart-home-assistant"
  description = "Deploys Home Assistant, which controls and automates smart home devices"
  visibility  = "public"

  template {
    owner      = "tonylea"
    repository = github_repository.template_helm_chart.name
  }

  allow_squash_merge     = false
  allow_merge_commit     = true
  allow_rebase_merge     = false
  delete_branch_on_merge = true

  lifecycle {
    ignore_changes = [pages]
  }
}

resource "github_repository_vulnerability_alerts" "helm_chart_home_assistant" {
  repository = github_repository.helm_chart_home_assistant.name
  enabled    = true
}

resource "github_repository_pages" "helm_chart_home_assistant" {
  repository = github_repository.helm_chart_home_assistant.name
  build_type = "workflow"
}

resource "tls_private_key" "helm_chart_home_assistant_release" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "helm_chart_home_assistant_release" {
  repository = github_repository.helm_chart_home_assistant.name
  title      = "release"
  key        = tls_private_key.helm_chart_home_assistant_release.public_key_openssh
  read_only  = false
}

resource "github_actions_secret" "helm_chart_home_assistant_release_key" {
  repository  = github_repository.helm_chart_home_assistant.name
  secret_name = "RELEASE_DEPLOY_KEY"
  value       = tls_private_key.helm_chart_home_assistant_release.private_key_openssh
}

resource "github_repository_ruleset" "helm_chart_home_assistant_main" {
  name        = "main"
  repository  = github_repository.helm_chart_home_assistant.name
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
      allowed_merge_methods           = ["merge"]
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
