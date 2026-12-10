resource "github_repository" "ansible_mac_mini_m4_16" {
  name        = "ansible-mac-mini-m4-16"
  description = "Ansible playbook, inventory and requirements for mac-mini-m4-16, run by hand on it against itself"
  visibility  = "private"

  auto_init = true

  allow_squash_merge     = false
  allow_merge_commit     = true
  allow_rebase_merge     = true
  delete_branch_on_merge = true
}
