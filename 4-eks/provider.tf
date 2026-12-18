terraform {
  required_version = ">= 1.5.7"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.59.0"
    }
  }

  backend "s3" {
    bucket         = "81-state-remote"
    key            = "expense-eks"
    region         = "us-east-1"
    dynamodb_table = "81.online"
    encrypt        = true
  }
}

provider "aws" {
  region = "us-east-1"
}
