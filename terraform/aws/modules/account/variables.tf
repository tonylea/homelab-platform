variable "account_id" {
  description = "ID of the AWS account the buckets and users live in, which their names and policies are built from"
  type        = string
}

variable "budget_alert_email" {
  description = "Email address the budget notifies"
  type        = string
  sensitive   = true
}
