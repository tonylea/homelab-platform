resource "github_repository" "homelab_inventory" {
  name        = "homelab-inventory"
  description = "Ansible inventory for the homelab's nodes, kept private so their names and addresses stay out of the main repo"
  visibility  = "private"

  auto_init = true

  allow_squash_merge     = false
  allow_merge_commit     = true
  allow_rebase_merge     = true
  delete_branch_on_merge = true

  lifecycle {
    ignore_changes = [auto_init]
  }
}

resource "github_repository_vulnerability_alerts" "homelab_inventory" {
  repository = github_repository.homelab_inventory.name
  enabled    = true
}
