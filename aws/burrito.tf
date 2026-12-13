# materia の Burrito が使う role とバケット。
locals {
  # スタックごとに Namespace を分け、自分の state しか触れないようにする。aws だけは下で管理者にする。
  burrito_stacks = {
    aws        = { state_prefix = "alicization/aws" }
    cloudflare = { state_prefix = "alicization/cloudflare" }
    mackerel   = { state_prefix = "alicization/mackerel" }
    potash     = { state_prefix = "potash" }
  }

  burrito_roles = merge(
    { for name, stack in local.burrito_stacks : name => "system:serviceaccount:burrito-${name}:burrito-runner" },
    { datastore = "system:serviceaccount:burrito-system:burrito-datastore" },
  )
}

data "aws_iam_policy_document" "burrito_assume" {
  for_each = local.burrito_roles

  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.materia.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${aws_iam_openid_connect_provider.materia.url}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${aws_iam_openid_connect_provider.materia.url}:sub"
      values   = [each.value]
    }
  }
}

resource "aws_iam_role" "burrito" {
  for_each = local.burrito_roles

  name               = "burrito-${each.key}"
  assume_role_policy = data.aws_iam_policy_document.burrito_assume[each.key].json
}

data "aws_iam_policy_document" "burrito_state" {
  for_each = local.burrito_stacks

  # backend は init で workspace の一覧を引き、state の有無を 404 で判断する。prefix で絞るとどちらも 403 になる。
  # 他のスタックについて分かるのは key の名前だけ。
  statement {
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.tfstate.arn]
  }

  statement {
    actions   = ["s3:GetObject", "s3:PutObject"]
    resources = ["${aws_s3_bucket.tfstate.arn}/${each.value.state_prefix}/*"]
  }

  # 消せるのはロックだけ。state は消せない。
  statement {
    actions   = ["s3:DeleteObject"]
    resources = ["${aws_s3_bucket.tfstate.arn}/${each.value.state_prefix}/*.tflock"]
  }
}

resource "aws_iam_role_policy" "burrito_state" {
  for_each = local.burrito_stacks

  name   = "state"
  role   = aws_iam_role.burrito[each.key].id
  policy = data.aws_iam_policy_document.burrito_state[each.key].json
}

# IAM を書ける時点で管理者になれるので、権限を絞っても守りにならない。
# この role には、materia を操作できる者、alicization か materia の main に書ける者、
# 下の rokoucha-burrito と materia-oidc.tf のバケットに書ける者がなれる。
resource "aws_iam_role_policy_attachment" "burrito_aws_admin" {
  role       = aws_iam_role.burrito["aws"].name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# plan の結果、ログ、リポジトリの写し。秘密が入りうるので state と同じく非公開にする。
resource "aws_s3_bucket" "burrito" {
  bucket = "rokoucha-burrito"
}

resource "aws_s3_bucket_public_access_block" "burrito" {
  bucket = aws_s3_bucket.burrito.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "burrito" {
  bucket = aws_s3_bucket.burrito.id

  rule {
    id     = "expire-runs"
    status = "Enabled"

    # repositories/ の写しは更新がない限り使い続けるので消さない。
    filter {
      prefix = "layers/"
    }

    expiration {
      days = 30
    }
  }
}

data "aws_iam_policy_document" "burrito_datastore" {
  statement {
    actions   = ["s3:ListBucket"]
    resources = [aws_s3_bucket.burrito.arn]
  }

  statement {
    actions   = ["s3:GetObject", "s3:PutObject", "s3:DeleteObject"]
    resources = ["${aws_s3_bucket.burrito.arn}/*"]
  }
}

resource "aws_iam_role_policy" "burrito_datastore" {
  name   = "datastore"
  role   = aws_iam_role.burrito["datastore"].id
  policy = data.aws_iam_policy_document.burrito_datastore.json
}
