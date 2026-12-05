terraform {
  required_providers {
    mackerel = {
      version = "0.15.0"
      source  = "mackerelio-labs/mackerel"
    }
  }
  cloud {
    hostname     = "app.terraform.io"
    organization = "rokoucha"
    workspaces {
      name = "alicization-mackerel"
    }
  }

}
