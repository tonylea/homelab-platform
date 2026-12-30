data "onepassword_item" "cluster_values" {
  vault = data.onepassword_vault.homelab.uuid
  title = "cluster-values"
}

locals {
  cluster_values = merge([
    for section in data.onepassword_item.cluster_values.section : {
      for field in section.field : field.label => field.value
    }
  ]...)

  base_domain  = local.cluster_values["base-domain"]
  infra_domain = local.cluster_values["infra-domain"]
}
