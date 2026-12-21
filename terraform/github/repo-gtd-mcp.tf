resource "github_repository" "gtd_mcp" {
  name        = "gtd-mcp"
  description = "MCP server for running Getting Things Done from Claude, starting with OmniFocus"
  visibility  = "private"

  allow_squash_merge     = false
  allow_merge_commit     = true
  allow_rebase_merge     = true
  delete_branch_on_merge = true
}

resource "github_repository_vulnerability_alerts" "gtd_mcp" {
  repository = github_repository.gtd_mcp.name
  enabled    = true
}
