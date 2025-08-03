variable "aws_region" {
  default = "us-east-1"
}

variable "frontend_bucket_name" {
  default = "bookings-app-frontend"
}

variable "domain_name" {
  default = "app.addattostudio.com" # actualizar si usas dominio propio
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
