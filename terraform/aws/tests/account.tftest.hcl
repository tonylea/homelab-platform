mock_provider "aws" {}

variables {
  account_id         = "example"
  budget_alert_email = "alerts@example.invalid"
}

run "every_bucket_is_versioned_and_closed_to_the_public" {
  command = plan

  module {
    source = "./modules/account"
  }

  assert {
    condition = (
      toset(keys(aws_s3_bucket.bucket)) == toset(["terrakube-spike", "terrakube-state", "cnpg-backups"])
      && aws_s3_bucket.bucket["terrakube-spike"].bucket == "terrakube-spike-example"
      && aws_s3_bucket.bucket["terrakube-state"].bucket == "terrakube-state-example"
      && aws_s3_bucket.bucket["cnpg-backups"].bucket == "cnpg-backups-example"
    )
    error_message = "the three buckets must be named <prefix>-<account id>"
  }

  assert {
    condition = alltrue([
      for versioning in aws_s3_bucket_versioning.bucket :
      versioning.versioning_configuration[0].status == "Enabled"
    ])
    error_message = "every bucket must have versioning Enabled"
  }

  assert {
    condition = alltrue([
      for name in keys(aws_s3_bucket.bucket) :
      aws_s3_bucket_public_access_block.bucket[name].block_public_acls
      && aws_s3_bucket_public_access_block.bucket[name].block_public_policy
      && aws_s3_bucket_public_access_block.bucket[name].ignore_public_acls
      && aws_s3_bucket_public_access_block.bucket[name].restrict_public_buckets
    ])
    error_message = "every bucket must block all four kinds of public access"
  }
}

run "terrakube_user_reaches_only_the_spike_and_state_buckets" {
  command = plan

  module {
    source = "./modules/account"
  }

  assert {
    condition = (
      aws_iam_user.bucket_user["terrakube-s3"].name == "terrakube-s3"
      && aws_iam_user.bucket_user["terrakube-s3"].path == "/"
      && aws_iam_user_policy.bucket_user["terrakube-s3"].name == "terrakube-bucket"
    )
    error_message = "user terrakube-s3 must carry the inline policy terrakube-bucket"
  }

  assert {
    condition = jsondecode(aws_iam_user_policy.bucket_user["terrakube-s3"].policy) == {
      Version = "2012-10-17"
      Statement = [
        {
          Effect   = "Allow"
          Action   = ["s3:ListBucket", "s3:GetBucketLocation"]
          Resource = ["arn:aws:s3:::terrakube-spike-example", "arn:aws:s3:::terrakube-state-example"]
        },
        {
          Effect   = "Allow"
          Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
          Resource = ["arn:aws:s3:::terrakube-spike-example/*", "arn:aws:s3:::terrakube-state-example/*"]
        },
      ]
    }
    error_message = "terrakube-bucket must list and read, write and delete objects in the spike and state buckets only"
  }
}

run "cnpg_backups_user_reaches_only_the_backup_bucket" {
  command = plan

  module {
    source = "./modules/account"
  }

  assert {
    condition = (
      aws_iam_user.bucket_user["cnpg-backups"].name == "cnpg-backups"
      && aws_iam_user.bucket_user["cnpg-backups"].path == "/"
      && aws_iam_user_policy.bucket_user["cnpg-backups"].name == "cnpg-backups-bucket"
    )
    error_message = "user cnpg-backups must carry the inline policy cnpg-backups-bucket"
  }

  assert {
    condition = jsondecode(aws_iam_user_policy.bucket_user["cnpg-backups"].policy) == {
      Version = "2012-10-17"
      Statement = [
        {
          Effect   = "Allow"
          Action   = ["s3:ListBucket", "s3:GetBucketLocation"]
          Resource = ["arn:aws:s3:::cnpg-backups-example"]
        },
        {
          Effect   = "Allow"
          Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
          Resource = ["arn:aws:s3:::cnpg-backups-example/*"]
        },
      ]
    }
    error_message = "cnpg-backups-bucket must list and read, write and delete objects in the backup bucket only"
  }
}

run "budget_is_two_dollars_a_month_and_emails_at_80_actual_and_100_forecasted" {
  command = plan

  module {
    source = "./modules/account"
  }

  assert {
    condition = (
      aws_budgets_budget.monthly_cost.budget_type == "COST"
      && aws_budgets_budget.monthly_cost.time_unit == "MONTHLY"
      && aws_budgets_budget.monthly_cost.limit_amount == "2"
      && aws_budgets_budget.monthly_cost.limit_unit == "USD"
    )
    error_message = "the budget must be 2 USD of monthly cost"
  }

  assert {
    condition = length([
      for notification in aws_budgets_budget.monthly_cost.notification :
      notification
      if notification.comparison_operator == "GREATER_THAN"
      && notification.threshold == 80
      && notification.threshold_type == "PERCENTAGE"
      && notification.notification_type == "ACTUAL"
      && notification.subscriber_email_addresses == toset(["alerts@example.invalid"])
    ]) == 1
    error_message = "the budget must email at 80 percent of actual spend"
  }

  assert {
    condition = length([
      for notification in aws_budgets_budget.monthly_cost.notification :
      notification
      if notification.comparison_operator == "GREATER_THAN"
      && notification.threshold == 100
      && notification.threshold_type == "PERCENTAGE"
      && notification.notification_type == "FORECASTED"
      && notification.subscriber_email_addresses == toset(["alerts@example.invalid"])
    ]) == 1
    error_message = "the budget must email at 100 percent of forecasted spend"
  }

  assert {
    condition     = length(aws_budgets_budget.monthly_cost.notification) == 2
    error_message = "the budget must have exactly the two notifications"
  }
}
