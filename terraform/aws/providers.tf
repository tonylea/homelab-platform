provider "onepassword" {
  service_account_token = var.op_service_account_token
}

data "onepassword_vault" "homelab" {
  name = "Homelab"
}

provider "aws" {
  region     = "eu-north-1"
  access_key = local.aws_credentials["AccessKeyId"]
  secret_key = local.aws_credentials["SecretAccessKey"]
}
