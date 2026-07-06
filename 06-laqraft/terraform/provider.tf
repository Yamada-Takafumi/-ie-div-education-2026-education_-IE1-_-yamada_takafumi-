# AWSプロバイダー設定（TerraformでAWSリソースを操作するための基本設定）

provider "aws" {
  region = "ap-northeast-1" # 利用するAWSリージョン
  default_tags {            # 作成する全リソースに共通タグを自動付与
    tags = {
      ManagedBy = "Terraform" # 管理ツール識別タグ
      Env       = var.env     # 環境名（環境特性を定義）
    }
  }
}