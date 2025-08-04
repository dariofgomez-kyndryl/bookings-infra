# Define your API Gateway REST API
resource "aws_api_gateway_rest_api" "booking_api" {
  name        = "BookingAPI"
  description = "API for booking slots"
  tags        = var.tags
}

# Define your API Gateway Resource for '/bookings'
resource "aws_api_gateway_resource" "booking" {
  rest_api_id = aws_api_gateway_rest_api.booking_api.id
  parent_id   = aws_api_gateway_rest_api.booking_api.root_resource_id
  path_part   = "bookings"
}

# --- POST /bookings -> createBooking (Your existing Lambda integration) ---
resource "aws_api_gateway_method" "post_booking" {
  rest_api_id   = aws_api_gateway_rest_api.booking_api.id
  resource_id   = aws_api_gateway_resource.booking.id
  http_method   = "POST"
  authorization = "NONE"
  api_key_required = false # Ensure this is false if not using API keys
}

resource "aws_api_gateway_integration" "post_booking_integration" { # Renombrado para claridad
  rest_api_id             = aws_api_gateway_rest_api.booking_api.id
  resource_id             = aws_api_gateway_resource.booking.id
  http_method             = aws_api_gateway_method.post_booking.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = "arn:aws:apigateway:${var.aws_region}:lambda:path/2015-03-31/functions/${var.lambda_arns.create_booking}/invocations"
}

# 4. Ensure your POST method response declares CORS headers for browser
# (Lambda Proxy will actually send them, but method needs to declare)
resource "aws_api_gateway_method_response" "post_booking_200" { # Usando el nombre consistente
  rest_api_id = aws_api_gateway_rest_api.booking_api.id
  resource_id = aws_api_gateway_resource.booking.id
  http_method = aws_api_gateway_method.post_booking.http_method
  status_code = "200"

  response_models = {
    "application/json" = "Empty"
  }

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin"  = false,
    "method.response.header.Access-Control-Allow-Methods" = true,
    "method.response.header.Access-Control-Allow-Headers" = true,
  }
}

# Note: For AWS_PROXY integration, aws_api_gateway_integration_response for POST
# is generally NOT needed for CORS, as the Lambda function is expected to return
# the CORS headers itself. You only need it if you want to explicitly map/override
# Lambda's response headers, which is less common for simple CORS.
# resource "aws_api_gateway_integration_response" "post_bookings_integration_200" { ... }

# --- CORS Configuration for /bookings resource (OPTIONS method) ---

# 1. Define the OPTIONS method for the /bookings resource
resource "aws_api_gateway_method" "options_booking" { # Usando el nombre consistente
  rest_api_id   = aws_api_gateway_rest_api.booking_api.id # Corregido
  resource_id   = aws_api_gateway_resource.booking.id # Corregido
  http_method   = "OPTIONS"
  authorization = "NONE"
  api_key_required = false
  #integration_type = "MOCK"
}
# Explicitly define the MOCK integration for the OPTIONS method
resource "aws_api_gateway_integration" "options_booking_integration" {
  rest_api_id = aws_api_gateway_rest_api.booking_api.id
  resource_id = aws_api_gateway_resource.booking.id
  http_method = aws_api_gateway_method.options_booking.http_method
  type        = "MOCK"
  request_templates = {
    "application/json" = jsonencode({statusCode = 200}) # Basic empty request body
  }
}

# 2. Define the Method Response for OPTIONS (what browser expects)
resource "aws_api_gateway_method_response" "options_booking_200" { # Usando el nombre consistente
  rest_api_id = aws_api_gateway_rest_api.booking_api.id # Corregido
  resource_id = aws_api_gateway_resource.booking.id # Corregido
  http_method = aws_api_gateway_method.options_booking.http_method # Corregido
  status_code = "200"

  response_models = {
    "application/json" = "Empty"
  }

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = false,
    "method.response.header.Access-Control-Allow-Methods" = false,
    "method.response.header.Access-Control-Allow-Origin"  = false
  }
}

# 3. Define the Integration Response for OPTIONS (what API Gateway returns)
resource "aws_api_gateway_integration_response" "options_booking_integration_200" { # Usando el nombre consistente
  rest_api_id = aws_api_gateway_rest_api.booking_api.id # Corregido
  resource_id = aws_api_gateway_resource.booking.id # Corregido
  http_method = aws_api_gateway_method.options_booking.http_method # Corregido
  status_code = aws_api_gateway_method_response.options_booking_200.status_code # Corregido

  response_templates = {
  }

  response_parameters = {
    # Replace with your CloudFront URL. Using '*' is discouraged for production.
    "method.response.header.Access-Control-Allow-Origin"  = "'*'", 
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'",
    "method.response.header.Access-Control-Allow-Methods" = "'OPTIONS,POST'" # Include all methods your API supports
  }
  
  depends_on = [aws_api_gateway_integration.options_booking_integration] 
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

# --- API Gateway Deployment and Stage ---

resource "aws_api_gateway_deployment" "deployment" {
  rest_api_id = aws_api_gateway_rest_api.booking_api.id # Corregido

  # This ensures a new deployment happens if any of the linked resources change.
  # Add other methods/integrations/responses if they are part of this deployment.
  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_method.post_booking.id,
      aws_api_gateway_integration.post_booking_integration.id, # Corregido
      aws_api_gateway_method_response.post_booking_200.id, # Corregido
      aws_api_gateway_method.options_booking.id, # Añadido
      aws_api_gateway_method_response.options_booking_200.id, # Añadido
      aws_api_gateway_integration_response.options_booking_integration_200.id, # Añadido
      # Add more if you have other methods/integrations
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "aws_api_gateway_stage" "booking_api_stage" {
  deployment_id = aws_api_gateway_deployment.deployment.id
  rest_api_id   = aws_api_gateway_rest_api.booking_api.id # Corregido
  stage_name    = var.stack_id
}
