locals {
  existing_project_name = "homelab"

  existing_key_names = {
    ansible           = "ansible"
    none              = "none"
    homelab           = "homelab-deploy-key"
    homelab_inventory = "homelab-inventory-deploy-key"
  }

  existing_inventories = {
    nodes             = { name = "nodes", template = "cluster" }
    terraform_default = { name = "terraform-default", template = "pagerduty" }
  }

  existing_repository_names = {
    homelab           = "homelab"
    homelab_inventory = "homelab-inventory"
  }

  existing_template_names = {
    cluster   = "cluster"
    pagerduty = "pagerduty"
  }

  existing_environments = {
    empty     = { name = "empty", template = "cluster" }
    pagerduty = { name = "pagerduty", template = "pagerduty" }
  }

  existing_deploy_key_repositories = {
    homelab           = "homelab"
    homelab_inventory = "homelab-inventory"
  }

  existing_deploy_key_title = "semaphore"

  project_path = "project/${data.semaphoreui_project.existing.id}"
}

data "semaphoreui_project" "existing" {
  name = local.existing_project_name
}

data "semaphoreui_project_key" "existing" {
  for_each = local.existing_key_names

  project_id = data.semaphoreui_project.existing.id
  name       = each.value
}

data "semaphoreui_project_inventory" "existing" {
  for_each = local.existing_inventories

  project_id = data.semaphoreui_project.existing.id
  id         = data.semaphoreui_project_template.existing[each.value.template].inventory_id

  lifecycle {
    postcondition {
      condition     = self.name == each.value.name
      error_message = "The inventory used by the ${each.value.template} template is named ${self.name}, not ${each.value.name}."
    }
  }
}

data "semaphoreui_project_repository" "existing" {
  for_each = local.existing_repository_names

  project_id = data.semaphoreui_project.existing.id
  name       = each.value
}

data "semaphoreui_project_template" "existing" {
  for_each = local.existing_template_names

  project_id = data.semaphoreui_project.existing.id
  name       = each.value
}

data "semaphoreui_project_environment" "existing" {
  for_each = local.existing_environments

  project_id = data.semaphoreui_project.existing.id
  id         = data.semaphoreui_project_template.existing[each.value.template].environment_id

  lifecycle {
    postcondition {
      condition     = self.name == each.value.name
      error_message = "The environment used by the ${each.value.template} template is not named ${each.value.name}."
    }
  }
}

data "github_repository_deploy_keys" "existing" {
  for_each = local.existing_deploy_key_repositories

  repository = each.value

  lifecycle {
    postcondition {
      condition     = length([for key in self.keys : key if key.title == local.existing_deploy_key_title]) == 1
      error_message = "${each.value} must have exactly one deploy key titled ${local.existing_deploy_key_title}."
    }
  }
}

locals {
  existing_deploy_key_ids = {
    for name, keys in data.github_repository_deploy_keys.existing :
    name => one([for key in keys.keys : key.id if key.title == local.existing_deploy_key_title])
  }
}

import {
  to = semaphoreui_project.homelab
  id = local.project_path
}

import {
  to = semaphoreui_project_key.ansible
  id = "${local.project_path}/key/${data.semaphoreui_project_key.existing["ansible"].id}"
}

import {
  to = semaphoreui_project_key.none
  id = "${local.project_path}/key/${data.semaphoreui_project_key.existing["none"].id}"
}

import {
  to = semaphoreui_project_key.homelab
  id = "${local.project_path}/key/${data.semaphoreui_project_key.existing["homelab"].id}"
}

import {
  to = semaphoreui_project_key.homelab_inventory
  id = "${local.project_path}/key/${data.semaphoreui_project_key.existing["homelab_inventory"].id}"
}

import {
  to = semaphoreui_project_environment.empty
  id = "${local.project_path}/environment/${data.semaphoreui_project_environment.existing["empty"].id}"
}

import {
  to = semaphoreui_project_environment.pagerduty
  id = "${local.project_path}/environment/${data.semaphoreui_project_environment.existing["pagerduty"].id}"
}

import {
  to = semaphoreui_project_inventory.nodes
  id = "${local.project_path}/inventory/${data.semaphoreui_project_inventory.existing["nodes"].id}"
}

import {
  to = semaphoreui_project_inventory.terraform_default
  id = "${local.project_path}/inventory/${data.semaphoreui_project_inventory.existing["terraform_default"].id}"
}

import {
  to = semaphoreui_project_template.cluster
  id = "${local.project_path}/template/${data.semaphoreui_project_template.existing["cluster"].id}"
}

import {
  to = semaphoreui_project_template.pagerduty
  id = "${local.project_path}/template/${data.semaphoreui_project_template.existing["pagerduty"].id}"
}

import {
  to = semaphoreui_project_repository.homelab
  id = "${local.project_path}/repository/${data.semaphoreui_project_repository.existing["homelab"].id}"
}

import {
  to = semaphoreui_project_repository.homelab_inventory
  id = "${local.project_path}/repository/${data.semaphoreui_project_repository.existing["homelab_inventory"].id}"
}

import {
  to = github_repository_deploy_key.homelab
  id = "${local.existing_deploy_key_repositories["homelab"]}:${local.existing_deploy_key_ids["homelab"]}"
}

import {
  to = github_repository_deploy_key.homelab_inventory
  id = "${local.existing_deploy_key_repositories["homelab_inventory"]}:${local.existing_deploy_key_ids["homelab_inventory"]}"
}
