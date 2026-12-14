output "short_names" {
  description = "Sorted short names of the group's hosts: each inventory name up to its first dot"
  value       = sort(local.short_names)

  precondition {
    condition     = local.group_definition != null
    error_message = "the inventory must define the group at its top level"
  }

  precondition {
    condition     = alltrue([for child in local.child_groups : try(child.children, null) == null])
    error_message = "a child of the group must not have children of its own, as only one level is read"
  }

  precondition {
    condition     = length(local.short_names) > 0
    error_message = "the group and its children must hold at least one host"
  }

  precondition {
    condition     = length(local.short_names) == length(local.inventory_names)
    error_message = "two hosts of the group must not share a short name"
  }
}
