mock_provider "github" {}

variables {
  name                = "example-repository"
  description         = "The example repository"
  template_repository = "example-template"
}

run "the_release_key_is_a_write_deploy_key_and_the_workflow_secret" {
  command = apply

  module {
    source = "./modules/repository"
  }

  assert {
    condition = (
      !github_repository_deploy_key.release.read_only
      && github_repository_deploy_key.release.key == tls_private_key.release.public_key_openssh
      && github_actions_secret.release_deploy_key.secret_name == "RELEASE_DEPLOY_KEY"
      && github_actions_secret.release_deploy_key.value == tls_private_key.release.private_key_openssh
    )
    error_message = "the release's write deploy key must be the public half of the key whose private half is RELEASE_DEPLOY_KEY"
  }
}
