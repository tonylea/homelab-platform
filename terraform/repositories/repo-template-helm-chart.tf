resource "github_repository" "template_helm_chart" {
  name        = "template-helm-chart"
  description = "Starting files for a new Helm chart repo"
  visibility  = "public"
  is_template = true
  auto_init   = true

  allow_squash_merge     = false
  allow_merge_commit     = true
  allow_rebase_merge     = true
  delete_branch_on_merge = true

  lifecycle {
    ignore_changes = [auto_init]
  }
}

resource "github_repository_vulnerability_alerts" "template_helm_chart" {
  repository = github_repository.template_helm_chart.name
  enabled    = true
}

resource "github_actions_repository_permissions" "template_helm_chart" {
  repository = github_repository.template_helm_chart.name
  enabled    = false
}

resource "github_repository_ruleset" "template_helm_chart_main" {
  name        = "main"
  repository  = github_repository.template_helm_chart.name
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["refs/heads/main"]
      exclude = []
    }
  }

  rules {
    deletion         = true
    non_fast_forward = true

    pull_request {
      required_approving_review_count = 0
      allowed_merge_methods           = ["merge", "rebase"]
    }
  }
}
