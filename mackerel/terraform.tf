terraform {
  required_providers {
    mackerel = {
      version = "0.15.0"
      source  = "mackerelio-labs/mackerel"
    }
  }
  backend "s3" {
    bucket       = "rokoucha-tfstate"
    key          = "alicization/mackerel/terraform.tfstate"
    region       = "ap-northeast-1"
    encrypt      = true
    use_lockfile = true
  }
}
