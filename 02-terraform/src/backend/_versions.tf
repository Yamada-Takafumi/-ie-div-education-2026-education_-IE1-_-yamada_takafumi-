terraform {
  required_version = ">= 1.11.4"

  required_providers {
    aws = {
      version = "= 5.100.0"
      source  = "hashicorp/aws"
    }
  }

  # backend "s3" {
  #   bucket       = "YYYYMMDD-YOURNAME-tfbackend"
  #   key          = "backend/terraform.tfstate"
  #   encrypt      = true
  #   region       = "ap-northeast-1"
  #   use_lockfile = true
  # }
}

provider "aws" {
  region = "ap-northeast-1"

  default_tags {
    tags = {
      Owner = var.name
    }
  }
}
