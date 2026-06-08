terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # All state stored in S3 backend with DynamoDB locking
  # LƯU Ý: Bạn cần tạo S3 bucket và DynamoDB table trước (dùng code trong thư mục bootstrap)
  # Sau đó bỏ comment block backend này và chạy lại `terraform init`
  # backend "s3" {
  #   bucket         = "my-tfstate-bucket-unique-name-123"
  #   key            = "web-app/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-lock-table"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region
}
