resource "github_repository" "ansible_role_ufw_firewall" {
  name        = "ansible-role-ufw-firewall"
  description = "Installs ufw, denies incoming traffic by default and allows SSH from the LAN"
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

resource "github_repository_vulnerability_alerts" "ansible_role_ufw_firewall" {
  repository = github_repository.ansible_role_ufw_firewall.name
  enabled    = true
}

resource "tls_private_key" "ansible_role_ufw_firewall_release" {
  algorithm = "ED25519"
}

resource "github_repository_deploy_key" "ansible_role_ufw_firewall_release" {
  repository = github_repository.ansible_role_ufw_firewall.name
  title      = "release"
  key        = tls_private_key.ansible_role_ufw_firewall_release.public_key_openssh
  read_only  = false
}

resource "github_actions_secret" "ansible_role_ufw_firewall_release_key" {
  repository  = github_repository.ansible_role_ufw_firewall.name
  secret_name = "RELEASE_DEPLOY_KEY"
  value       = tls_private_key.ansible_role_ufw_firewall_release.private_key_openssh
}

resource "github_repository_ruleset" "ansible_role_ufw_firewall_main" {
  name        = "main"
  repository  = github_repository.ansible_role_ufw_firewall.name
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
