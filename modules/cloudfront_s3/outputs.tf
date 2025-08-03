output "cloudfront_domain_name" {
  description = "CloudFront domain for accessing the frontend"
  value       = aws_cloudfront_distribution.frontend.domain_name
}

output "bucket_name" {
  value = aws_s3_bucket.frontend.id
}
