# Alicization

シンセサイズの秘技 «Synthesis Ritual»

## Structure

各ディレクトリが Terraform Cloud の workspace に対応する。

- `aws/` — AWS Organizations, IAM Identity Center, Terraform Cloud 用 OIDC
- `cloudflare/` — Cloudflare アカウントと DNS ゾーン
- `mackerel/` — Mackerel の監視設定
- `terraform-cloud/` — Terraform Cloud の organization / project / workspace 自体

## How to deploy

main に push すると Terraform Cloud の VCS 連携で plan / apply される。
実行は Terraform Cloud 上なので手元にクレデンシャルは不要。

## How to use terraform cli

Terraform のバージョンは `.terraform-version` で固定している。
Terraform Cloud の workspace もこのファイルを参照するので、バージョンを上げるときはここだけ変える。

```sh
terraform login
terraform -chdir=cloudflare init
terraform -chdir=cloudflare plan
```

provider を更新したら全プラットフォーム分の lock を取り直す。

```sh
terraform -chdir=<workspace> providers lock -platform=linux_amd64 -platform=darwin_arm64
```

## License

Copyright 2023 Rokoucha

Released under the Apache License, Version 2.0, see LICENSE.
