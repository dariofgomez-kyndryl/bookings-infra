output "lambda_arns" {
  value = {
    get_slots     = aws_lambda_function.get_slots.arn
    create_booking = aws_lambda_function.create_booking.arn
    get_booking   = aws_lambda_function.get_booking.arn
  }
}
