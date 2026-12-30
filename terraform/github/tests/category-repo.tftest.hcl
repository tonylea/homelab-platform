mock_provider "github" {}

mock_provider "onepassword" {}

variables {
  name                 = "example-category"
  description          = "The example apps"
  template_repository  = "example-template"
  base_domain          = "base.example.invalid"
  infra_domain         = "infra.example.invalid"
  onepassword_vault_id = "example-vault"
}

run "category_repo_is_public_and_starts_from_the_template" {
  command = apply

  module {
    source = "./modules/category-repo"
  }

  assert {
    condition = (
      github_repository.category.name == "example-category"
      && github_repository.category.description == "The example apps"
      && github_repository.category.visibility == "public"
    )
    error_message = "the category repository must be public under the name and description it was given"
  }

  assert {
    condition = (
      github_repository.category.template[0].owner == "tonylea"
      && github_repository.category.template[0].repository == "example-template"
    )
    error_message = "the category repository must be created from the template it was given"
  }

  assert {
    condition = (
      github_repository_vulnerability_alerts.category.repository == "example-category"
      && github_repository_vulnerability_alerts.category.enabled
    )
    error_message = "vulnerability alerts must be on"
  }
}

run "argocd_and_terrakube_read_with_a_key_stored_in_1password" {
  command = apply

  module {
    source = "./modules/category-repo"
  }

  assert {
    condition = (
      github_repository_deploy_key.argocd_and_terrakube.repository == "example-category"
      && github_repository_deploy_key.argocd_and_terrakube.title == "argocd-and-terrakube"
      && github_repository_deploy_key.argocd_and_terrakube.read_only
      && github_repository_deploy_key.argocd_and_terrakube.key == tls_private_key.argocd_and_terrakube.public_key_openssh
      && tls_private_key.argocd_and_terrakube.algorithm == "ED25519"
    )
    error_message = "Argo CD and Terrakube need a read-only ED25519 deploy key on the category repository"
  }

  assert {
    condition = (
      onepassword_item.argocd_and_terrakube_deploy_key.title == "example-category-deploy-key"
      && onepassword_item.argocd_and_terrakube_deploy_key.vault == "example-vault"
      && onepassword_item.argocd_and_terrakube_deploy_key.category == "password"
      && onepassword_item.argocd_and_terrakube_deploy_key.password == tls_private_key.argocd_and_terrakube.private_key_openssh
    )
    error_message = "the read key's private half must be the password of the 1Password item Argo CD and Terrakube look up"
  }

  assert {
    condition     = tls_private_key.argocd_and_terrakube.private_key_openssh != tls_private_key.release.private_key_openssh
    error_message = "the read key must be separate from the release key"
  }
}

run "category_repo_releases_with_its_own_write_key" {
  command = apply

  module {
    source = "./modules/category-repo"
  }

  assert {
    condition = (
      github_repository_deploy_key.release.repository == "example-category"
      && github_repository_deploy_key.release.title == "release"
      && !github_repository_deploy_key.release.read_only
      && github_repository_deploy_key.release.key == tls_private_key.release.public_key_openssh
      && tls_private_key.release.algorithm == "ED25519"
    )
    error_message = "the release needs a write ED25519 deploy key of its own"
  }

  assert {
    condition = (
      github_actions_secret.release_deploy_key.repository == "example-category"
      && github_actions_secret.release_deploy_key.secret_name == "RELEASE_DEPLOY_KEY"
      && github_actions_secret.release_deploy_key.value == tls_private_key.release.private_key_openssh
    )
    error_message = "the versioning workflow reads the release key's private half as RELEASE_DEPLOY_KEY"
  }
}

run "leak_check_is_given_both_domains" {
  command = apply

  module {
    source = "./modules/category-repo"
  }

  assert {
    condition = (
      github_actions_secret.domains.repository == "example-category"
      && github_actions_secret.domains.secret_name == "DOMAINS"
      && github_actions_secret.domains.value == "base.example.invalid infra.example.invalid"
    )
    error_message = "DOMAINS must hold both domains separated by one space"
  }
}

run "category_main_takes_pull_requests_and_only_deploy_keys_bypass" {
  command = apply

  module {
    source = "./modules/category-repo"
  }

  assert {
    condition = (
      github_repository_ruleset.main.name == "main"
      && github_repository_ruleset.main.repository == "example-category"
      && github_repository_ruleset.main.target == "branch"
      && github_repository_ruleset.main.enforcement == "active"
      && github_repository_ruleset.main.conditions[0].ref_name[0].include == tolist(["refs/heads/main"])
      && length(github_repository_ruleset.main.conditions[0].ref_name[0].exclude) == 0
    )
    error_message = "an active ruleset must cover main"
  }

  assert {
    condition = (
      length(github_repository_ruleset.main.bypass_actors) == 1
      && github_repository_ruleset.main.bypass_actors[0].actor_type == "DeployKey"
      && github_repository_ruleset.main.bypass_actors[0].bypass_mode == "always"
    )
    error_message = "only deploy keys may bypass, so the release can push to main"
  }

  assert {
    condition = (
      github_repository_ruleset.main.rules[0].deletion
      && github_repository_ruleset.main.rules[0].non_fast_forward
      && github_repository_ruleset.main.rules[0].pull_request[0].required_approving_review_count == 0
      && toset(github_repository_ruleset.main.rules[0].pull_request[0].allowed_merge_methods) == toset(["merge", "rebase"])
    )
    error_message = "main must not be deleted or force-pushed, and must change only by a merged or rebased pull request"
  }

  assert {
    condition = toset([
      for check in github_repository_ruleset.main.rules[0].required_status_checks[0].required_check :
      check.context
    ]) == toset(["linting", "testing"])
    error_message = "a pull request must pass exactly the linting and testing checks"
  }
}

run "an_empty_base_domain_is_rejected" {
  command = plan

  module {
    source = "./modules/category-repo"
  }

  variables {
    base_domain = ""
  }

  expect_failures = [var.base_domain]
}

run "an_empty_infra_domain_is_rejected" {
  command = plan

  module {
    source = "./modules/category-repo"
  }

  variables {
    infra_domain = " "
  }

  expect_failures = [var.infra_domain]
}
