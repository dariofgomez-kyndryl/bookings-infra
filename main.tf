module "cloudfront_s3" {
  source      = "./modules/cloudfront_s3"
  bucket_name = "${var.frontend_bucket_name}-${var.stack_id}"
  domain_name = var.domain_name
  stack_id    = var.stack_id
  aws_region  = var.aws_region
  tags        = var.tags
}

module "dynamodb" {
  source   = "./modules/dynamodb"
  stack_id = var.stack_id
  tags     = var.tags
}

module "lambdas" {
  source     = "./modules/lambda"
  stack_id   = var.stack_id
  aws_region = var.aws_region
  tags       = var.tags
}

module "api_gateway" {
  source      = "./modules/api_gateway"
  stack_id    = var.stack_id
  lambda_arns = module.lambdas.lambda_arns
  aws_region  = var.aws_region
  tags        = var.tags
}
