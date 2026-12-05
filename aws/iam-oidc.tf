data "tls_certificate" "tfc" {
  url = "https://app.terraform.io"
}

resource "aws_iam_openid_connect_provider" "tfc" {
  client_id_list = [
    "aws.workload.identity"
  ]
  thumbprint_list = [
    data.tls_certificate.tfc.certificates[0].sha1_fingerprint
  ]
  url = data.tls_certificate.tfc.url
}

data "aws_iam_policy_document" "tfc_assume_role" {
  statement {
    actions = [
      "sts:AssumeRoleWithWebIdentity"
    ]
    effect = "Allow"
    condition {
      test     = "StringEquals"
      values   = tolist(aws_iam_openid_connect_provider.tfc.client_id_list)
      variable = "app.terraform.io:aud"
    }
    condition {
      test = "StringLike"
      values = [
        "organization:rokoucha:project:alicization:workspace:alicization-aws:run_phase:*"
      ]
      variable = "app.terraform.io:sub"
    }
    principals {
      identifiers = [
        aws_iam_openid_connect_provider.tfc.arn
      ]
      type = "Federated"
    }
  }
}

resource "aws_iam_role" "tfc" {
  assume_role_policy = data.aws_iam_policy_document.tfc_assume_role.json
  name               = "alicization-tfc-iam-oidc-provider-role"
}

resource "aws_iam_role_policy_attachment" "tfc_administrator_access" {
  role       = aws_iam_role.tfc.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# deprecated な managed_policy_arns から移行するため、既存のアタッチを取り込む。適用後に削除する。
import {
  to = aws_iam_role_policy_attachment.tfc_administrator_access
  id = "alicization-tfc-iam-oidc-provider-role/arn:aws:iam::aws:policy/AdministratorAccess"
}
