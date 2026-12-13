terraform {
  required_providers {
    aws = {
      version = "6.75.0"
      source  = "hashicorp/aws"
    }
  }
  backend "s3" {
    bucket       = "rokoucha-tfstate"
    key          = "alicization/aws/terraform.tfstate"
    region       = "ap-northeast-1"
    encrypt      = true
    use_lockfile = true
  }
}
