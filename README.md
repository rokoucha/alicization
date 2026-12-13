# Alicization

シンセサイズの秘技 «Synthesis Ritual»

## Structure

共通のインフラだけを置く。アプリ固有のインフラは、各アプリのリポジトリの `infra/` に置く。

- `aws/` — AWS Organizations, IAM Identity Center, 全スタックの state を置く S3 バケット
- `cloudflare/` — Cloudflare アカウントと DNS ゾーン
- `mackerel/` — Mackerel の監視設定

各ディレクトリが1つのスタックで、state は S3 バケット `rokoucha-tfstate` の `<repo>/<component>/terraform.tfstate` に入る（リポジトリにスタックが1つなら `<repo>/terraform.tfstate`）。
state には webhook URL などの秘密も入る。旧版も同じ扱いにする。

## How to deploy

手元から [OpenTofu](https://opentofu.org/) で apply する。main に push しても何も適用されない。
OpenTofu のバージョンは `.opentofu-version` で固定している。

```sh
export AWS_PROFILE=rokoucha-sso-admin
aws sso login
tofu -chdir=<stack> init
tofu -chdir=<stack> plan -out=tfplan
tofu -chdir=<stack> apply tfplan
```

AWS の認証は state の読み書きのため、どのスタックでも要る。ほかに次の環境変数を渡す。

- `cloudflare/`: `CLOUDFLARE_API_TOKEN`
- `mackerel/`: `MACKEREL_API_KEY`, `TF_VAR_WATCHDOGS_WEBHOOK_URL`

provider は版を完全に固定する。更新したら全プラットフォーム分の lock を取り直す。

```sh
tofu -chdir=<stack> providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64
```

## License

Copyright 2023 Rokoucha

Released under the Apache License, Version 2.0, see LICENSE.
