terraform {
  backend "s3" {
    bucket         = "tfstate-data-lake-dev"
    key            = "data-lake/terraform.tfstate"
    region         = "eu-central-1"
    encrypt        = true
    dynamodb_table = "terraform-locks"
  }
}
