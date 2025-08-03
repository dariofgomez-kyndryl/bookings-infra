variable "bucket_name" {
  description = "Name of the S3 bucket for the frontend"
  type        = string
}

variable "domain_name" {
  description = "Custom domain name (optional, for future Route 53/SSL)"
  type        = string
  default     = ""
}
