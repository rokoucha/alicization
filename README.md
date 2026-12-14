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

main にマージすると、materia の Burrito がすぐに plan し（GitHub の webhook が届かなければ5分ほど）、そのまま [OpenTofu](https://opentofu.org/) で apply する。途中に承認はない。
24時間ごとにも plan と apply をするので、ここで管理しているものは、画面や手元で変えても main の内容に戻る。画面で新しく作ったものは見つけられない。失敗と、直らない差分は Mackerel が知らせる。
OpenTofu のバージョンは `.opentofu-version` で固定している。

マージする前に、手元で plan を見る。

```sh
export AWS_PROFILE=rokoucha-sso-admin
aws sso login
tofu -chdir=<stack> init
tofu -chdir=<stack> plan
```

AWS の認証は state の読み書きのため、どのスタックでも要る。ほかに次の環境変数を渡す。

- `cloudflare/`: `CLOUDFLARE_API_TOKEN`
- `mackerel/`: `MACKEREL_API_KEY`, `TF_VAR_WATCHDOGS_WEBHOOK_URL`

Burrito が動かないときは、手元で apply してから同じ変更を main に入れる。

provider は版を完全に固定する。更新したら全プラットフォーム分の lock を取り直す。

```sh
tofu -chdir=<stack> providers lock -platform=linux_amd64 -platform=linux_arm64 -platform=darwin_arm64
```

## License

Copyright 2023 Rokoucha

Released under the Apache License, Version 2.0, see LICENSE.
