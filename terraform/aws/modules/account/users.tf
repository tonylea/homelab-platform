locals {
  bucket_users = {
    terrakube-s3 = {
      policy_name     = "terrakube-bucket"
      bucket_prefixes = ["terrakube-spike", "terrakube-state"]
    }
    cnpg-backups = {
      policy_name     = "cnpg-backups-bucket"
      bucket_prefixes = ["cnpg-backups"]
    }
  }

  bucket_user_policies = {
    for user, settings in local.bucket_users : user => {
      Version = "2012-10-17"
      Statement = [
        {
          Effect   = "Allow"
          Action   = ["s3:ListBucket", "s3:GetBucketLocation"]
          Resource = [for prefix in settings.bucket_prefixes : local.bucket_arns[prefix]]
        },
        {
          Effect   = "Allow"
          Action   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
          Resource = [for prefix in settings.bucket_prefixes : "${local.bucket_arns[prefix]}/*"]
        },
      ]
    }
  }
}

resource "aws_iam_user" "bucket_user" {
  for_each = local.bucket_users

  name = each.key
  path = "/"
}

resource "aws_iam_user_policy" "bucket_user" {
  for_each = local.bucket_users

  user   = aws_iam_user.bucket_user[each.key].name
  name   = each.value.policy_name
  policy = jsonencode(local.bucket_user_policies[each.key])
}
