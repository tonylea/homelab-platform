locals {
  imported_bucket_names = {
    for prefix in ["terrakube-spike", "terrakube-state", "cnpg-backups"] :
    prefix => "${prefix}-${data.aws_caller_identity.current.account_id}"
  }
  imported_user_policies = {
    terrakube-s3 = "terrakube-bucket"
    cnpg-backups = "cnpg-backups-bucket"
  }
}

import {
  for_each = local.imported_bucket_names

  to = module.account.aws_s3_bucket.bucket[each.key]
  id = each.value
}

import {
  for_each = local.imported_bucket_names

  to = module.account.aws_s3_bucket_versioning.bucket[each.key]
  id = each.value
}

import {
  for_each = local.imported_bucket_names

  to = module.account.aws_s3_bucket_public_access_block.bucket[each.key]
  id = each.value
}

import {
  for_each = local.imported_user_policies

  to = module.account.aws_iam_user.bucket_user[each.key]
  id = each.key
}

import {
  for_each = local.imported_user_policies

  to = module.account.aws_iam_user_policy.bucket_user[each.key]
  id = "${each.key}:${each.value}"
}
