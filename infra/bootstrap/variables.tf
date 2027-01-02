variable "region" {
  description = "AWS region for all resources"
  type        = string
  default     = "us-east-1" # N. Virginia
}

variable "state_bucket_name" {
  description = "Name of the state bucket (must be unique across all of AWS)"
  type        = string
  default     = "linkly-tfstate-atharva2109"
}

variable "alert_email" {
  description = "Email address that receives budget alerts"
  type        = string
}

variable "monthly_budget_usd" {
  description = "Monthly budget in US dollars"
  type        = number
  default     = 10
}
