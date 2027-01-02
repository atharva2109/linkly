# --- Terraform state storage ---

# Encrypted by default with S3-managed keys. A customer-managed KMS key costs
# extra each month and isn't needed for this project.
#trivy:ignore:AWS-0132
resource "aws_s3_bucket" "state" {
  bucket = var.state_bucket_name

  # Losing state means Terraform forgets what it created
  lifecycle {
    prevent_destroy = true
  }
}

# Keep old versions so a broken state file can be recovered
resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# --- Budget alerts ---

resource "aws_budgets_budget" "monthly" {
  name         = "linkly-monthly"
  budget_type  = "COST"
  limit_amount = tostring(var.monthly_budget_usd)
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  # Count spending before credits, so alerts work while credits cover the bill
  cost_types {
    include_credit = false
    include_refund = false
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 50
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.alert_email]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.alert_email]
  }
}

output "state_bucket" {
  value = aws_s3_bucket.state.bucket
}
