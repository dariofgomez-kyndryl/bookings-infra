module "cloudfront_s3" {
  source      = "./modules/cloudfront_s3"
  bucket_name = var.frontend_bucket_name
  domain_name = var.domain_name
}

module "dynamodb" {
  source = "./modules/dynamodb"
}

module "lambdas" {
  source = "./modules/lambda"
}

module "api_gateway" {
  source      = "./modules/api_gateway"
  lambda_arns = module.lambdas.lambda_arns
}
