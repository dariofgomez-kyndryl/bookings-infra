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
