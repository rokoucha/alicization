resource "aws_organizations_account" "rokoucha" {
  email = "esazeumo@8c7042.org"
  name  = "rokoucha"

  lifecycle {
    prevent_destroy = true
  }
}
