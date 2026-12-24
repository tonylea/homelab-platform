mock_provider "github" {}

variables {
  formula_source_repository = "example-tool"
}

run "tap_is_public_under_the_name_brew_tap_expects" {
  command = apply

  module {
    source = "./modules/homebrew-tap"
  }

  assert {
    condition     = github_repository.homebrew_tap.name == "homebrew-tap"
    error_message = "brew tap tonylea/tap clones the repository tonylea/homebrew-tap, so that must be its name"
  }

  assert {
    condition     = github_repository.homebrew_tap.visibility == "public"
    error_message = "the tap must be public so brew can clone it without credentials"
  }
}

run "tap_releases_with_its_own_write_key" {
  command = apply

  module {
    source = "./modules/homebrew-tap"
  }

  assert {
    condition = (
      github_repository_deploy_key.homebrew_tap_release.repository == "homebrew-tap"
      && !github_repository_deploy_key.homebrew_tap_release.read_only
      && github_repository_deploy_key.homebrew_tap_release.key == tls_private_key.homebrew_tap_release.public_key_openssh
    )
    error_message = "the tap needs a write deploy key of its own so its release can push the version bump to main"
  }

  assert {
    condition = (
      github_actions_secret.homebrew_tap_release_key.repository == "homebrew-tap"
      && github_actions_secret.homebrew_tap_release_key.secret_name == "RELEASE_DEPLOY_KEY"
      && github_actions_secret.homebrew_tap_release_key.value == tls_private_key.homebrew_tap_release.private_key_openssh
    )
    error_message = "the tap's versioning workflow reads its key's private half as RELEASE_DEPLOY_KEY in the tap itself"
  }

  assert {
    condition     = tls_private_key.homebrew_tap_release.private_key_openssh != tls_private_key.formula_release.private_key_openssh
    error_message = "the tap's release key must be separate from the key a formula's source repository pushes with"
  }
}

run "source_repository_holds_the_private_half_of_a_write_key_on_the_tap" {
  command = apply

  module {
    source = "./modules/homebrew-tap"
  }

  assert {
    condition     = github_repository_deploy_key.formula_release.repository == "homebrew-tap"
    error_message = "the deploy key must sit on the tap"
  }

  assert {
    condition     = !github_repository_deploy_key.formula_release.read_only
    error_message = "the deploy key must allow writes so the source repository's release can push the formula bump"
  }

  assert {
    condition     = github_repository_deploy_key.formula_release.key == tls_private_key.formula_release.public_key_openssh
    error_message = "the deploy key must be the public half of the generated key"
  }

  assert {
    condition     = github_actions_secret.formula_release_key.repository == "example-tool"
    error_message = "the private key must be a secret in the source repository, whose release pushes to the tap, not in the tap"
  }

  assert {
    condition     = github_actions_secret.formula_release_key.secret_name == "HOMEBREW_TAP_DEPLOY_KEY"
    error_message = "the source repository's release workflow reads the key as HOMEBREW_TAP_DEPLOY_KEY"
  }

  assert {
    condition     = github_actions_secret.formula_release_key.value == tls_private_key.formula_release.private_key_openssh
    error_message = "the secret must hold the private half of the deploy key's own key pair"
  }
}

run "tap_main_takes_pull_requests_and_only_deploy_keys_bypass" {
  command = apply

  module {
    source = "./modules/homebrew-tap"
  }

  assert {
    condition = (
      github_repository_ruleset.homebrew_tap_main.repository == "homebrew-tap"
      && github_repository_ruleset.homebrew_tap_main.enforcement == "active"
      && github_repository_ruleset.homebrew_tap_main.conditions[0].ref_name[0].include == tolist(["refs/heads/main"])
    )
    error_message = "an active ruleset must cover the tap's main"
  }

  assert {
    condition = (
      length(github_repository_ruleset.homebrew_tap_main.bypass_actors) == 1
      && github_repository_ruleset.homebrew_tap_main.bypass_actors[0].actor_type == "DeployKey"
      && github_repository_ruleset.homebrew_tap_main.bypass_actors[0].bypass_mode == "always"
    )
    error_message = "only deploy keys may bypass, so the source repository's release can push the bump straight to main"
  }

  assert {
    condition = (
      github_repository_ruleset.homebrew_tap_main.rules[0].deletion
      && github_repository_ruleset.homebrew_tap_main.rules[0].non_fast_forward
      && length(github_repository_ruleset.homebrew_tap_main.rules[0].pull_request) == 1
    )
    error_message = "main must not be deleted or force-pushed, and must change only by pull request"
  }

  assert {
    condition = toset([
      for check in github_repository_ruleset.homebrew_tap_main.rules[0].required_status_checks[0].required_check :
      check.context
    ]) == toset(["linting", "testing"])
    error_message = "a pull request to the tap must pass exactly the linting and testing checks"
  }
}
