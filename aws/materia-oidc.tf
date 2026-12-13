# materia の ServiceAccount が長期の鍵なしで AWS を使うための信頼設定。
# kube-apiserver は LAN 内にあって AWS から鍵を取りに来られないので、公開鍵だけをここで公開する。
# このバケットに書ける者は下のすべての role になれる。aws/ の apply 以外で書き込まない。PowerUserAccess でも書けるので、管理者でない人には割り当てない。
locals {
  materia_issuer = "https://${aws_s3_bucket.materia_oidc.bucket_regional_domain_name}"

  materia_oidc_documents = {
    ".well-known/openid-configuration" = jsonencode({
      issuer                                = local.materia_issuer
      jwks_uri                              = "${local.materia_issuer}/openid/v1/jwks"
      response_types_supported              = ["id_token"]
      subject_types_supported               = ["public"]
      id_token_signing_alg_values_supported = ["RS256"]
      claims_supported                      = ["aud", "iat", "iss", "sub"]
    })
    # kubectl get --raw /openid/v1/jwks の内容。ServiceAccount の署名鍵を替えるときは、先に新旧を並べて入れる。
    "openid/v1/jwks" = file("${path.module}/materia-jwks.json")
  }
}

resource "aws_s3_bucket" "materia_oidc" {
  bucket = "rokoucha-materia-oidc"

  lifecycle {
    prevent_destroy = true
  }
}

# 公開するのは下の bucket policy で許可した2つの文書だけ。ACL での公開は塞ぐ。
resource "aws_s3_bucket_public_access_block" "materia_oidc" {
  bucket = aws_s3_bucket.materia_oidc.id

  block_public_acls       = true
  block_public_policy     = false
  ignore_public_acls      = true
  restrict_public_buckets = false
}

data "aws_iam_policy_document" "materia_oidc" {
  statement {
    sid       = "PublicReadDiscovery"
    actions   = ["s3:GetObject"]
    resources = [for key in keys(local.materia_oidc_documents) : "${aws_s3_bucket.materia_oidc.arn}/${key}"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }
  }
}

resource "aws_s3_bucket_policy" "materia_oidc" {
  bucket = aws_s3_bucket.materia_oidc.id
  policy = data.aws_iam_policy_document.materia_oidc.json

  depends_on = [aws_s3_bucket_public_access_block.materia_oidc]
}

resource "aws_s3_object" "materia_oidc" {
  for_each = local.materia_oidc_documents

  bucket       = aws_s3_bucket.materia_oidc.id
  key          = each.key
  content      = each.value
  content_type = "application/json"
}

resource "aws_iam_openid_connect_provider" "materia" {
  url            = local.materia_issuer
  client_id_list = ["sts.amazonaws.com"]

  depends_on = [aws_s3_bucket_policy.materia_oidc, aws_s3_object.materia_oidc]

  lifecycle {
    prevent_destroy = true
  }
}
