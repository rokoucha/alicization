# Alicization

シンセサイズの秘技 «Synthesis Ritual»

## Structure

各ディレクトリが Terraform Cloud の workspace `alicization-<ディレクトリ名>` に対応する。

- `aws/` — AWS Organizations, IAM Identity Center, Terraform Cloud 用 OIDC
- `cloudflare/` — Cloudflare アカウントと DNS ゾーン
- `mackerel/` — Mackerel の監視設定
- `terraform-cloud/` — Terraform Cloud の organization / project / workspace 自体

## Terraform Cloud の構成

workspace は他リポジトリの分も含めて、すべて `terraform-cloud/` で定義する。

- **project** = GitHub リポジトリ（このリポジトリの workspace は project `alicization` に入る）
- **workspace** = そのリポジトリの中の、認証情報と影響範囲の単位
  - 名前は `<repo>-<component>`。そのリポジトリの workspace が1つだけなら `<repo>`

アプリのリポジトリで IaC を始めるときは、以下の手順で行う。

1. Terraform Cloud の GitHub App の installation に、そのリポジトリへのアクセスを追加する
   - リポジトリは SHA-1 形式であること。HCP Terraform は SHA-256 のリポジトリを取り込めない（`mismatched algorithms: client sha1; server sha256`）。形式は後から変えられないので、作るときに確認する
2. `terraform-cloud/workspaces.tf` の `local.workspaces` に、`repository` と `working_directory` を指定した workspace を追加する（project は自動でリポジトリ名になる）
3. provider の認証情報を用意する。workspace は `auto_apply` で作られるので、ここが抜けていると最初の push で run が失敗する
   - AWS: `aws/` でその workspace 専用の OIDC Role を作る（`sub` を `organization:rokoucha:project:<repo>:workspace:<workspace>:run_phase:*` で絞る）。そのうえで workspace の `variables` に `TFC_AWS_PROVIDER_AUTH` と `TFC_AWS_RUN_ROLE_ARN` を追加する
   - Cloudflare など: 権限を絞った token を作り、workspace の `variables` に追加する
   - LAN 内の機器: workspace に `agent_pool = "materia"` を指定する。リモートランナーからは届かないので、materia の HCP Terraform agent（materia リポジトリの `system/tfc-agent`）で run する。agent token は state に残さないよう UI の agent pool 画面で発行し、1Password の項目に入れる
   - 誤った push でデータを消しうる対象は `auto_apply = false` にして、apply を UI で確認する
4. 2 の apply が終わってから、アプリのリポジトリの `working_directory` に次の内容で Terraform を置く。先にローカルで `terraform init` すると、VCS 連携のない空の workspace ができてしまう。Terraform のバージョンはこのリポジトリの `.terraform-version` に合わせる

```hcl
terraform {
  cloud {
    organization = "rokoucha"
    workspaces {
      name = "<workspace>"
    }
  }
}
```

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
