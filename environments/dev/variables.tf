variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "alert_email" {
  type        = string
  description = "Email address for alerts"
}

variable "monthly_budget" {
  type        = number
  default     = 25
  description = "Monthly budget in USD"
}
