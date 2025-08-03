variable "lambda_arns" {
  description = "ARNs of the Lambda functions"
  type = object({
    get_slots      = string
    create_booking = string
    get_booking    = string
  })
}

variable "stack_id" {
  description = "Environment stack ID"
  type        = string
  default     = "prod"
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
variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}
