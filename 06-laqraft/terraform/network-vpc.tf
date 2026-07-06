# trivy:ignore:AVD-AWS-0178

# VPC（仮想プライベートクラウド）定義

data "external" "vpc" {
  program = ["/bin/bash", "./naming.sh", "vpc"]
}

resource "aws_vpc" "main" {
  cidr_block           = "10.100.200.0/24" # VPC全体のIPアドレス範囲
  enable_dns_hostnames = true              # インスタンスにDNSホスト名を自動割り当て（内部通信やVPCエンドポイントで必須）
  tags = {
    Name = data.external.vpc.result.name
  }
}
