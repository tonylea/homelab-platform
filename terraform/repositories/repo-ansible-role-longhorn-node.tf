resource "github_repository" "ansible_role_longhorn_node" {
  name        = "ansible-role-longhorn-node"
  description = "Prepares a node for Longhorn: iSCSI, NFS and a dedicated data partition"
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

resource "github_repository_vulnerability_alerts" "ansible_role_longhorn_node" {
  repository = github_repository.ansible_role_longhorn_node.name
  enabled    = true
}

resource "tls_private_key" "ansible_role_longhorn_node_release" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "ansible_role_longhorn_node_release" {
  repository = github_repository.ansible_role_longhorn_node.name
  title      = "release"
  key        = tls_private_key.ansible_role_longhorn_node_release.public_key_openssh
  read_only  = false
}

resource "github_actions_secret" "ansible_role_longhorn_node_release_key" {
  repository  = github_repository.ansible_role_longhorn_node.name
  secret_name = "RELEASE_DEPLOY_KEY"
  value       = tls_private_key.ansible_role_longhorn_node_release.private_key_openssh
}

resource "github_repository_ruleset" "ansible_role_longhorn_node_main" {
  name        = "main"
  repository  = github_repository.ansible_role_longhorn_node.name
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
