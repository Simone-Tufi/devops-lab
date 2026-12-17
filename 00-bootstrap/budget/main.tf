# Allarme budget per l'account del lab. Da applicare UNA volta, prima degli scenari.
# Uso:
#   terraform init
#   terraform apply -var 'alert_email=tua@email' -var 'monthly_limit_usd=10'

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = { Project = "devops-lab", Scenario = "bootstrap" }
  }
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "alert_email" {
  type        = string
  description = "Email che riceve gli avvisi di spesa"
}

variable "monthly_limit_usd" {
  type    = string
  default = "10"
}

resource "aws_budgets_budget" "lab" {
  name         = "devops-lab-monthly"
  budget_type  = "COST"
  limit_amount = var.monthly_limit_usd
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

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
