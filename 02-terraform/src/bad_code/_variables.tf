variable "name" {
  description = "実行者の名前。各リソースの接頭辞として使用されます。"
  type        = string
}

variable "unused_variable" {
  type    = string
  default = "never_used"
}
