# tfstate ファイルについて

terraform が管理しているリソースの現在の状態を保持するファイルとして、tfstate ファイルというものがあります。  
デフォルトではローカルに tfstate ファイルが生成されますが、基本的に多数での開発の場合はリモートバックエンドで管理します。  
今回は tfstate ファイル保管用の S3 が存在するという前提のコードとなっていますので、事前に以下の手順で S3 バケットの作成をお願いします。

> ★ 重要  
> サンプルの terraform コードは東京リージョンを想定したコードとなっています。  
> 各部門の既存 AWS リソース作成状況次第で、VPC や Natgateway のクオータに引っかかり、デプロイに失敗するケースがあります。  
> その際はリージョンを変更してリソースを作成してください(※おすすめはバージニア北部)。

## バケット作成(★ 必須)

バケット作成手順は以下。

1. AWS マネジメントコンソールにログインし、`Amazon S3 > バケット`に遷移する。
1. 必要に応じてリージョンを変更
1. [バケット作成]を押下
1. 以下設定を行い、[バケット作成]を押下。
   - バケットタイプ：汎用
   - バケット名：ieji-education-tfstate-<個人名>
   - オブジェクト所有者：ACL 無効
   - パブリックアクセスを全てブロック
   - バケットのバージョニング：有効にする
   - デフォルトの暗号化：SSE-S3
   - バケットキー：有効にする

## 部門ごとにコード修正

1. TF_VAR.sh ファイルの修正を行ってください。(★ 必須)  
   `export TF_VAR_env=`の value に個人名を半角小文字英字入力して保存してください。  
   必要に応じてリージョンも変更してください。

   ```bash
   #!/bin/bash

   export TF_VAR_system=education
   export TF_VAR_env=<個人名> # ここ
   export TF_VAR_region=tokyo # ここ
   ```

1. terraform.tf ファイルの修正を行ってください。(★ 必須)  
    S3 バケットの指定に先ほど作成したバケット名を入力して保存してください。  
   例：

   ```bash
   backend "s3" {
      bucket  = "ieji-education-tfstate-<個人名>" # ここ
      region  = "ap-northeast-1" # ここ 作成したバケットのリージョンを指定
      key     = "2026-07-06/terraform.tfstate"
      encrypt = true
   }
   ```

1. provider.tf のファイルの修正を行ってください。(★ リージョンを ap-northeast-1 から変更する場合)  
   例：

   ```bash
   provider "aws" {
   region = "ap-northeast-1" # ここ 利用するAWSリージョン
   default_tags {
   tags = {
     ManagedBy = "Terraform" # 管理ツール識別タグ
     Env       = var.env     # 環境名（環境特性を定義）
   }
   }
   }
   ```

1. その他.tf ファイルの修正(★ 必須)

   一部コードの修正が必要な箇所があります。VPC やサブネットの CIDR です。  
   各部門の同アカウントでの競合にお気を付けください。部門の参加者同士話し合い決めてください。  
   必要に応じてハードコードしている値を修正してください。  
   「network-vpc.tf」と「network-subnet.tf」の修正は必須となります。

   ```tf
   #サンプルコード

   - network-vpc.tf

   data "external" "vpc" {
     program = ["/bin/bash", "./naming.sh", "vpc"]
   }

   resource "aws_vpc" "main" {
     cidr_block           = "10.100.200.0/24" # VPC全体のIPアドレス範囲　★変更箇所
     enable_dns_hostnames = true              # インスタンスにDNSホスト名を自動割り当て（内部通信やVPCエンドポイントで必須）
     tags = {
       Name = data.external.vpc.result.name
     }
   }

   #修正後

   - network-vpc.tf

   data "external" "vpc" {
     program = ["/bin/bash", "./naming.sh", "vpc"]
   }

   resource "aws_vpc" "main" {
     cidr_block           = "<任意のCIDR>" # VPC全体のIPアドレス範囲　★変更箇所
     enable_dns_hostnames = true              # インスタンスにDNSホスト名を自動割り当て（内部通信やVPCエンドポイントで必須）
     tags = {
       Name = data.external.vpc.result.name
     }
   }

   ```

   VPC やサブネットの CIDR の修正は必須ですが、他の tf ファイルの修正は任意です。  
   必要に応じて修正し、デプロイしてください。  
   東京リージョンではない場合は、「network-ssm-endpoint.tf」や「network-ssm-endpoint.tf」のコードの修正も必要となります。  
   リージョンを変更する場合は修正箇所を考えてみてください。

1. 以下コマンドを実行し、部門別の AWS アカウントにデプロイしてください。(★ 必須)  
   devcontainer でのデプロイになると想定しています。

   ```
   aws configure
   terraform init
   source ./TF_VAR.sh
   terraform validate
   terraform plan
   # Plan: 176 to add, 0 to change, 0 to destroy.
   terraform apply
   ```

   「Apply complete! Resources: 176 added, 0 changed, 0 destroyed.」と出力されれば OK です。

   terraform init を実行した際、  
   部門の IAM ユーザのポリシーによっては、MFA 認証のエラーが発生するケースがあります。  
   その場合はトークンを取得して、設定した上でてください。

   ```
    aws sts get-session-token --serial-number arn:aws:iam::<アカウントID>:mfa/<IAMユーザ> --token-code <ワンタイムパスコード>
   ```

## サンプルの terraform コードについて

サンプルコード品質確保のため、`tflint`や`trivy`のようなツールによる事前チェックは実施済みです。
