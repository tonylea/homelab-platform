variable "inventory_yaml" {
  description = "Ansible inventory in YAML, with the group defined at the top level and its child groups inline under it"
  type        = string
}

variable "group" {
  description = "Inventory group whose hosts, and its children's hosts, are listed"
  type        = string
}
