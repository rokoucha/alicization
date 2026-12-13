resource "cloudflare_account" "account" {
  name = "rokoucha"

  lifecycle {
    prevent_destroy = true
  }
}
