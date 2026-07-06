# Terraform全体の設定（プロバイダー、バージョン、State管理）

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.61.0" # AWSプロバイダーの必須バージョン（互換性・新機能対応）
    }
    external = {
      source  = "hashicorp/external"
      version = "2.3.2" # 外部コマンド実行用プロバイダー（naming.sh等の呼び出し用）
    }
  }
  required_version = "~> 1.11.4" # Terraform本体の必須バージョン（安定運用のため明示）

  # ステートファイル（リソース管理情報）をS3で管理
  backend "s3" {
    bucket  = "ieji-education-tfstate-sakurai" # S3バケット名
    region  = "ap-northeast-1"                 # バケットのリージョン
    key     = "2026-07-06/terraform.tfstate"   # ステートファイル格納先キー（ディレクトリ階層で管理）
    encrypt = true                             # ステートファイルの暗号化（セキュリティ対策）
  }
}
