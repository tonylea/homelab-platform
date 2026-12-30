provider "terrakube" {
  endpoint = "https://terrakube.example.invalid"
  token    = "unused"
}

override_resource {
  target          = terrakube_organization.homelab
  override_during = plan
  values = {
    id = "00000000-0000-0000-0000-000000000001"
  }
}

override_resource {
  target          = terrakube_organization_template.plan_approve_apply
  override_during = plan
  values = {
    id = "00000000-0000-0000-0000-000000000002"
  }
}

override_resource {
  target          = terrakube_ssh.homelab_platform
  override_during = plan
  values = {
    id = "00000000-0000-0000-0000-000000000005"
  }
}

override_resource {
  target          = terrakube_ssh.category_repo
  override_during = plan
  values = {
    id = "00000000-0000-0000-0000-000000000006"
  }
}

override_resource {
  target          = terrakube_workspace_vcs.workspace
  override_during = plan
  values = {
    id = "00000000-0000-0000-0000-000000000004"
  }
}

variables {
  workspaces = {
    terrakube = {
      repository_name = "homelab-platform"
      folder_name     = "terrakube"
    }
    example-category-dns = {
      repository_name = "example-category"
      folder_name     = "dns"
    }
  }
  workspace_service_account_tokens = {
    terrakube            = "unused"
    example-category-dns = "unused"
  }
  ssh_private_key     = "unused"
  terrakube_token     = "unused"
  category_repo_names = ["example-category", "other-category"]
  category_repo_ssh_private_keys = {
    example-category = "unused"
    other-category   = "unused"
  }
}

run "every_category_repo_gets_an_ssh_key_named_after_it" {
  command = plan

  module {
    source = "./modules/organization"
  }

  assert {
    condition     = toset(keys(terrakube_ssh.category_repo)) == toset(["example-category", "other-category"])
    error_message = "there must be one SSH key per category repository"
  }

  assert {
    condition = alltrue([
      for repo, key in terrakube_ssh.category_repo :
      key.name == repo
      && key.ssh_type == "ed25519"
      && key.organization_id == terrakube_organization.homelab.id
      && key.private_key_wo_version == 1
    ])
    error_message = "each category repository's ed25519 SSH key must be named after it and belong to the organisation"
  }
}

run "every_workspace_runs_the_approval_template_from_main" {
  command = plan

  module {
    source = "./modules/organization"
  }

  assert {
    condition = alltrue([
      for workspace in terrakube_workspace_vcs.workspace :
      workspace.template_id == terrakube_organization_template.plan_approve_apply.id
    ])
    error_message = "every workspace must use the Plan, approve and apply template"
  }

  assert {
    condition     = alltrue([for workspace in terrakube_workspace_vcs.workspace : workspace.require_approve_to_apply])
    error_message = "every workspace must require approval to apply"
  }

  assert {
    condition     = alltrue([for workspace in terrakube_workspace_vcs.workspace : workspace.iac_version == "1.11.3"])
    error_message = "every workspace must run Terraform 1.11.3"
  }

  assert {
    condition     = alltrue([for workspace in terrakube_workspace_vcs.workspace : workspace.branch == "main"])
    error_message = "every workspace must follow main"
  }

  assert {
    condition = (
      terrakube_workspace_vcs.workspace["terrakube"].repository == "git@github.com:tonylea/homelab-platform.git"
      && terrakube_workspace_vcs.workspace["terrakube"].folder == "/terraform/terrakube"
      && terrakube_workspace_vcs.workspace["terrakube"].ssh_id == terrakube_ssh.homelab_platform.id
    )
    error_message = "a platform workspace must run its folder of homelab-platform with that repository's SSH key"
  }

  assert {
    condition = (
      terrakube_workspace_vcs.workspace["example-category-dns"].repository == "git@github.com:tonylea/example-category.git"
      && terrakube_workspace_vcs.workspace["example-category-dns"].folder == "/terraform/dns"
      && terrakube_workspace_vcs.workspace["example-category-dns"].ssh_id == terrakube_ssh.category_repo["example-category"].id
    )
    error_message = "a category workspace must run its folder of the category repository with that repository's SSH key"
  }

  assert {
    condition = (
      terrakube_ssh.homelab_platform.name == "homelab-platform"
      && terrakube_ssh.homelab_platform.ssh_type == "ed25519"
      && terrakube_ssh.homelab_platform.organization_id == terrakube_organization.homelab.id
    )
    error_message = "the homelab-platform ed25519 SSH key must belong to the organisation"
  }
}

run "every_workspace_gets_a_sensitive_service_account_variable" {
  command = plan

  module {
    source = "./modules/organization"
  }

  assert {
    condition = alltrue([
      for name in keys(terrakube_workspace_vcs.workspace) :
      terrakube_workspace_variable.op_service_account_token[name].key == "TF_VAR_op_service_account_token"
      && terrakube_workspace_variable.op_service_account_token[name].category == "ENV"
      && terrakube_workspace_variable.op_service_account_token[name].sensitive
      && !terrakube_workspace_variable.op_service_account_token[name].hcl
    ])
    error_message = "every workspace needs a sensitive ENV variable TF_VAR_op_service_account_token"
  }
}

run "approval_precedes_every_apply_and_names_the_admin_team" {
  command = plan

  module {
    source = "./modules/organization"
  }

  assert {
    condition = (
      length(local.template_steps_of_type.approval) == 1
      && length(local.template_steps_of_type.terraformApply) > 0
      && alltrue([
        for apply in local.template_steps_of_type.terraformApply :
        local.template_steps_of_type.approval[0].step < apply.step
      ])
    )
    error_message = "the template must approve before every apply step"
  }

  assert {
    condition     = local.template_steps_of_type.approval[0].team == terrakube_team.admin.name
    error_message = "the approval step must name the team resource's name"
  }

  assert {
    condition     = terrakube_team.admin.role == "admin"
    error_message = "the approving team must be an admin team"
  }
}

run "terrakube_workspace_has_its_two_environment_variables" {
  command = plan

  module {
    source = "./modules/organization"
  }

  assert {
    condition = (
      terrakube_workspace_variable.terrakube_endpoint.key == "TERRAKUBE_ENDPOINT"
      && terrakube_workspace_variable.terrakube_endpoint.category == "ENV"
      && terrakube_workspace_variable.terrakube_endpoint.sensitive
      && !terrakube_workspace_variable.terrakube_endpoint.hcl
      && terrakube_workspace_variable.terrakube_token.key == "TERRAKUBE_TOKEN"
      && terrakube_workspace_variable.terrakube_token.category == "ENV"
      && terrakube_workspace_variable.terrakube_token.sensitive
      && !terrakube_workspace_variable.terrakube_token.hcl
    )
    error_message = "the terrakube workspace needs sensitive ENV variables TERRAKUBE_ENDPOINT and TERRAKUBE_TOKEN"
  }

  assert {
    condition = (
      terrakube_workspace_variable.terrakube_endpoint.workspace_id == terrakube_workspace_vcs.workspace["terrakube"].id
      && terrakube_workspace_variable.terrakube_token.workspace_id == terrakube_workspace_vcs.workspace["terrakube"].id
    )
    error_message = "both ENV variables belong to the terrakube workspace"
  }
}
