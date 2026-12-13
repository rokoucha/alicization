resource "cloudflare_zone" "sayn_wittgenstein" {
  account = {
    id = cloudflare_account.account.id
  }
  name = "sayn-wittgenste.in"

  lifecycle {
    prevent_destroy = true
  }
}

# メールを送受信しないドメインとして、なりすましと暗黙の MX（apex の A/AAAA）への配送を防ぐ
resource "cloudflare_dns_record" "sayn_wittgenste_in_mx_null" {
  zone_id  = cloudflare_zone.sayn_wittgenstein.id
  name     = "sayn-wittgenste.in"
  type     = "MX"
  content  = "."
  priority = 0
  ttl      = 1
}

resource "cloudflare_dns_record" "sayn_wittgenste_in_txt_spf" {
  zone_id = cloudflare_zone.sayn_wittgenstein.id
  name    = "sayn-wittgenste.in"
  type    = "TXT"
  content = "v=spf1 -all"
  ttl     = 1
}

resource "cloudflare_dns_record" "sayn_wittgenste_in_txt_dmarc" {
  zone_id = cloudflare_zone.sayn_wittgenstein.id
  name    = "_dmarc.sayn-wittgenste.in"
  type    = "TXT"
  content = "v=DMARC1; p=reject"
  ttl     = 1
}
