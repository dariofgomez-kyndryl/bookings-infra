data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "lambda_exec" {
  name               = "lambda_exec_role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_exec.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "get_slots" {
  function_name    = "getSlots"
  role             = aws_iam_role.lambda_exec.arn
  handler          = "getSlots.handler"
  runtime          = "nodejs22.x"
  filename         = "${path.module}/functions/getSlots.zip"
  source_code_hash = filebase64sha256("${path.module}/functions/getSlots.zip")
  tags             = var.tags
}

resource "aws_lambda_function" "create_booking" {
  function_name    = "createBooking"
  role             = aws_iam_role.lambda_exec.arn
  handler          = "createBooking.handler"
  runtime          = "nodejs22.x"
  filename         = "${path.module}/functions/createBooking.zip"
  source_code_hash = filebase64sha256("${path.module}/functions/createBooking.zip")
  tags             = var.tags
}

resource "aws_lambda_function" "get_booking" {
  function_name    = "getBooking"
  role             = aws_iam_role.lambda_exec.arn
  handler          = "getBooking.handler"
  runtime          = "nodejs22.x"
  filename         = "${path.module}/functions/getBooking.zip"
  source_code_hash = filebase64sha256("${path.module}/functions/getBooking.zip")
  tags             = var.tags
}
