resource "aws_api_gateway_rest_api" "booking_api" {
  name        = "BookingAPI"
  description = "API for booking slots"
  tags        = var.tags
}

resource "aws_api_gateway_resource" "slots" {
  rest_api_id = aws_api_gateway_rest_api.booking_api.id
  parent_id   = aws_api_gateway_rest_api.booking_api.root_resource_id
  path_part   = "slots"
}

resource "aws_api_gateway_resource" "booking" {
  rest_api_id = aws_api_gateway_rest_api.booking_api.id
  parent_id   = aws_api_gateway_rest_api.booking_api.root_resource_id
  path_part   = "booking"
}

resource "aws_api_gateway_resource" "booking_id" {
  rest_api_id = aws_api_gateway_rest_api.booking_api.id
  parent_id   = aws_api_gateway_resource.booking.id
  path_part   = "{id}"
}

# GET /slots -> getSlots
resource "aws_api_gateway_method" "get_slots" {
  rest_api_id   = aws_api_gateway_rest_api.booking_api.id
  resource_id   = aws_api_gateway_resource.slots.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "get_slots" {
  rest_api_id             = aws_api_gateway_rest_api.booking_api.id
  resource_id             = aws_api_gateway_resource.slots.id
  http_method             = aws_api_gateway_method.get_slots.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = "arn:aws:apigateway:${var.aws_region}:lambda:path/2015-03-31/functions/${var.lambda_arns.get_slots}/invocations"
}
# POST /booking -> createBooking
resource "aws_api_gateway_method" "post_booking" {
  rest_api_id   = aws_api_gateway_rest_api.booking_api.id
  resource_id   = aws_api_gateway_resource.booking.id
  http_method   = "POST"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "post_booking" {
  rest_api_id             = aws_api_gateway_rest_api.booking_api.id
  resource_id             = aws_api_gateway_resource.booking.id
  http_method             = aws_api_gateway_method.post_booking.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = "arn:aws:apigateway:${var.aws_region}:lambda:path/2015-03-31/functions/${var.lambda_arns.create_booking}/invocations"
}

# GET /booking/{id} -> getBooking
resource "aws_api_gateway_method" "get_booking_by_id" {
  rest_api_id   = aws_api_gateway_rest_api.booking_api.id
  resource_id   = aws_api_gateway_resource.booking_id.id
  http_method   = "GET"
  authorization = "NONE"
  request_parameters = {
    "method.request.path.id" = true
  }
}

resource "aws_api_gateway_integration" "get_booking_by_id" {
  rest_api_id             = aws_api_gateway_rest_api.booking_api.id
  resource_id             = aws_api_gateway_resource.booking_id.id
  http_method             = aws_api_gateway_method.get_booking_by_id.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = "arn:aws:apigateway:${var.aws_region}:lambda:path/2015-03-31/functions/${var.lambda_arns.get_booking}/invocations"
}

resource "aws_lambda_permission" "allow_api_gateway" {
  for_each = {
    get_slots      = var.lambda_arns.get_slots
    create_booking = var.lambda_arns.create_booking
    get_booking    = var.lambda_arns.get_booking
  }

  statement_id  = "AllowAPIGatewayInvoke-${each.key}"
  action        = "lambda:InvokeFunction"
  function_name = each.value
  principal     = "apigateway.amazonaws.com"
}

resource "aws_api_gateway_deployment" "deployment" {
  depends_on = [
    aws_api_gateway_integration.get_slots,
    aws_api_gateway_integration.post_booking,
    aws_api_gateway_integration.get_booking_by_id
  ]
  rest_api_id = aws_api_gateway_rest_api.booking_api.id
  #stage_name  = "prod"
}

resource "aws_api_gateway_stage" "booking_api_stage" {
  deployment_id = aws_api_gateway_deployment.deployment.id
  rest_api_id   = aws_api_gateway_rest_api.booking_api.id
  stage_name    = var.stack_id
}
