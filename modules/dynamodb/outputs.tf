output "slots_table_name" {
  value = aws_dynamodb_table.slots.name
}

output "bookings_table_name" {
  value = aws_dynamodb_table.bookings.name
}
