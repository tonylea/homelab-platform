locals {
  bucket_prefixes = toset(["terrakube-spike", "terrakube-state", "cnpg-backups"])
  bucket_names    = { for prefix in local.bucket_prefixes : prefix => "${prefix}-${var.account_id}" }
  bucket_arns     = { for prefix, name in local.bucket_names : prefix => "arn:aws:s3:::${name}" }
}

resource "aws_s3_bucket" "bucket" {
  for_each = local.bucket_names

  bucket = each.value
}

resource "aws_s3_bucket_versioning" "bucket" {
  for_each = local.bucket_prefixes

  bucket = aws_s3_bucket.bucket[each.key].id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "bucket" {
  for_each = local.bucket_prefixes

  bucket                  = aws_s3_bucket.bucket[each.key].id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
