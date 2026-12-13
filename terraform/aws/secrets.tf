ephemeral "onepassword_item" "aws_credentials" {
  vault = data.onepassword_vault.homelab.uuid
  title = "terrakube-workspace-aws"
}

data "onepassword_item" "budget_alert" {
  vault = data.onepassword_vault.homelab.uuid
  title = "aws-budget-alert"
}

locals {
  aws_credentials = merge([
    for section in ephemeral.onepassword_item.aws_credentials.section : {
      for field in section.field : field.label => field.value
    }
  ]...)

  budget_alert_fields = merge([
    for section in data.onepassword_item.budget_alert.section : {
      for field in section.field : field.label => field.value
    }
  ]...)
}
