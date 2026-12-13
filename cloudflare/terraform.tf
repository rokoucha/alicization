terraform {
  required_providers {
    cloudflare = {
      version = "5.30.0"
      source  = "cloudflare/cloudflare"
    }
  }
  backend "s3" {
    bucket       = "rokoucha-tfstate"
    key          = "alicization/cloudflare/terraform.tfstate"
    region       = "ap-northeast-1"
    encrypt      = true
    use_lockfile = true
  }
}
