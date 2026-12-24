module "homebrew_tap" {
  source = "./modules/homebrew-tap"

  formula_source_repository = github_repository.gtd_mcp.name
}
