# 共通変数定義ファイル

# システム名（未使用の場合はtflintで警告除外）
# tflint-ignore: terraform_unused_declarations
variable "system" {
  type = string
}

# 環境名（部門毎に定義）
# tflint-ignore: terraform_unused_declarations
variable "env" {
  type = string
}

# AWSリージョン（基本はprovider.tf内で利用）
# tflint-ignore: terraform_unused_declarations
variable "region" {
  type = string
}