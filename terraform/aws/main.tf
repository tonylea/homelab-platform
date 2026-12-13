data "aws_caller_identity" "current" {}

module "account" {
  source = "./modules/account"

  account_id         = data.aws_caller_identity.current.account_id
  budget_alert_email = local.budget_alert_fields["email"]
}
