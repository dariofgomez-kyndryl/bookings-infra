terraform {
  backend "s3" {
    bucket         = "tf-states-bookings"
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"
    #encrypt        = true
    #dynamodb_table = "terraform-locks" # opcional pero recomendado para locking
  }
}
