locals {
  inventory        = yamldecode(var.inventory_yaml)
  group_definition = try(local.inventory[var.group], null)
  child_groups     = try(values(local.group_definition.children), [])

  own_host_names   = try(keys(local.group_definition.hosts), [])
  child_host_names = flatten([for child in local.child_groups : try(keys(child.hosts), [])])
  inventory_names  = distinct(concat(local.own_host_names, local.child_host_names))

  short_names = distinct([for name in local.inventory_names : split(".", name)[0]])
}
