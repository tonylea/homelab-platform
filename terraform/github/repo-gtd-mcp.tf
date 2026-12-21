resource "github_repository" "gtd_mcp" {
  name        = "gtd-mcp"
  description = "MCP server for running Getting Things Done from Claude, starting with OmniFocus"
  visibility  = "public"

  allow_squash_merge     = false
  allow_merge_commit     = true
  allow_rebase_merge     = true
  delete_branch_on_merge = true
}

resource "github_repository_vulnerability_alerts" "gtd_mcp" {
  repository = github_repository.gtd_mcp.name
  enabled    = true
}

resource "github_repository_ruleset" "gtd_mcp_main" {
  name        = "main"
  repository  = github_repository.gtd_mcp.name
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
