resource "github_repository" "helm_chart_tfc_agent" {
  name        = "helm-chart-tfc-agent"
  description = "Deploys the HCP Terraform agent, which runs Terraform for workspaces from inside the cluster"
  visibility  = "public"

  template {
    owner      = "tonylea"
    repository = github_repository.template_helm_chart.name
  }

  allow_squash_merge     = false
  allow_merge_commit     = true
  allow_rebase_merge     = true
  delete_branch_on_merge = true

  lifecycle {
    ignore_changes = [pages]
  }
}

resource "github_repository_vulnerability_alerts" "helm_chart_tfc_agent" {
  repository = github_repository.helm_chart_tfc_agent.name
  enabled    = true
}

resource "github_repository_pages" "helm_chart_tfc_agent" {
  repository = github_repository.helm_chart_tfc_agent.name
  build_type = "workflow"
}

resource "tls_private_key" "helm_chart_tfc_agent_release" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "helm_chart_tfc_agent_release" {
  repository = github_repository.helm_chart_tfc_agent.name
  title      = "release"
  key        = tls_private_key.helm_chart_tfc_agent_release.public_key_openssh
  read_only  = false
}

resource "github_actions_secret" "helm_chart_tfc_agent_release_key" {
  repository  = github_repository.helm_chart_tfc_agent.name
  secret_name = "RELEASE_DEPLOY_KEY"
  value       = tls_private_key.helm_chart_tfc_agent_release.private_key_openssh
}

resource "github_repository_ruleset" "helm_chart_tfc_agent_main" {
  name        = "main"
  repository  = github_repository.helm_chart_tfc_agent.name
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
