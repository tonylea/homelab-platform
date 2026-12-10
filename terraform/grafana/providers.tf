provider "onepassword" {
  service_account_token = var.op_service_account_token
}

data "onepassword_vault" "homelab" {
  name = "Homelab"
}

ephemeral "onepassword_item" "grafana_admin" {
  vault = data.onepassword_vault.homelab.uuid
  title = "grafana-admin"
}

provider "grafana" {
  url  = "http://grafana.observability.svc"
  auth = "${ephemeral.onepassword_item.grafana_admin.username}:${ephemeral.onepassword_item.grafana_admin.password}"
}
