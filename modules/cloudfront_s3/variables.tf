variable "bucket_name" {
  description = "Name of the S3 bucket for the frontend"
  type        = string
}

variable "domain_name" {
  description = "Custom domain name (optional, for future Route 53/SSL)"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Tags for AWS resources"
  type        = map(string)
  default = {
    Environment = "prod"
    Project     = "booking-app"
    Owner       = "Dario Gomez Baez"
    Source      = "Terraform"
  }
}

variable "stack_id" {
  description = "Environment stack ID"
  type        = string
  default     = "prod"
}

variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}
