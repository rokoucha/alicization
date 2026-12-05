terraform {
  required_providers {
    aws = {
      version = "6.75.0"
      source  = "hashicorp/aws"
    }
    tls = {
      version = "4.4.2"
      source  = "hashicorp/tls"
    }
  }
  cloud {
    hostname     = "app.terraform.io"
    organization = "rokoucha"
    workspaces {
      name = "alicization-aws"
    }
  }
}
