# trivy:ignore:AVD-AWS-0053
# trivy:ignore:AVD-AWS-0054

# 外部スクリプト(naming.sh)を実行し、命名規則に従ったセキュリティグループ名を取得
data "external" "backend_alb_sg" {
  program = ["/bin/bash", "./naming.sh", "backend-alb_sg"]
}

# バックエンド用のALB（Application Load Balancer）向けセキュリティグループ定義
resource "aws_security_group" "backend_alb" {
  # セキュリティグループ名（命名規則に従い外部スクリプトで生成）
  name = data.external.backend_alb_sg.result.name

  # セキュリティグループの説明（環境名と用途を明記）
  description = "${var.env} Backend ALB SG"

  # 所属させるVPCのID
  vpc_id = aws_vpc.main.id

  # タグ設定: Nameタグに命名規則で取得した名前をセット
  tags = {
    Name = data.external.backend_alb_sg.result.name
  }
}

# インバウンドルール（受信許可）
# HTTP(80番ポート)をTISの許可IPレンジ(local.allowed_tis)からのみ許可
resource "aws_vpc_security_group_ingress_rule" "backend_alb_http" {
  for_each          = toset(local.allowed_tis)
  security_group_id = aws_security_group.backend_alb.id
  description       = "Allow HTTP from TIS CIDR"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = each.key
}

# アウトバウンドルール（送信許可）
resource "aws_vpc_security_group_egress_rule" "backend_alb_to_vpc" {
  security_group_id = aws_security_group.backend_alb.id
  description       = "Allow all to VPC"
  ip_protocol       = "-1"
  cidr_ipv4         = aws_vpc.main.cidr_block
}

# TISが許可するIPレンジ一覧（セキュリティグループ等で利用）
locals {
  allowed_tis = [
    # サブネット・単一IPを含むTIS利用ネットワーク一覧（2024年6月時点）
    "148.109.22.128/27",
    "148.109.23.0/27",
    "133.186.8.144/29",
    "20.48.62.251/32",
    "48.218.153.239/32",
    "66.159.200.220/32",
    "66.159.200.77/32",
    "114.141.123.22/32",
    "134.238.7.226/32",
    "134.238.4.193/32",
    "114.141.125.94/32",
    "114.141.122.90/32",
    "114.141.125.11/32",
    "165.85.1.28/32",
    "165.85.1.29/32",
    "165.85.1.30/32",
    "165.85.1.31/32",
    "165.85.61.200/32",
    "165.85.61.201/32",
    "165.85.61.117/32",
    "165.85.61.129/32",
    "165.85.61.133/32",
    "165.85.61.58/32",
    "208.127.111.82/32",
    "208.127.32.108/32",
    "133.186.1.142/32",
    "221.255.132.30/32",
    "220.216.71.166/32",
    "220.151.27.38/32",
    "125.103.20.56/29",
    "124.35.68.80/29",
    "124.36.47.88/29",
    "219.120.174.136/29",
    "125.103.20.48/29",
    "113.37.50.248/29",
    "221.114.181.104/29",
    "220.151.44.152/29",
    "208.127.162.59/32",
    "137.83.213.59/32",
    "66.159.200.105/32",
    "128.77.47.112/32",
    "137.83.213.5/32",
    "137.83.213.49/32",
    "66.159.194.216/32",
    "66.159.194.217/32",
    "114.141.127.34/32",
    "114.141.127.35/32",
    "114.141.127.57/32",
    "114.141.127.58/32",
    "165.85.206.64/32",
    "165.85.206.65/32",
    "128.77.80.230/32",
    "128.77.80.231/32",
    "208.127.160.38/32",
    "66.159.199.209/32",
    "66.159.207.219/32",
    "66.159.196.99/32",
    "165.1.249.19/32",
    "165.1.249.190/32"
  ]
}
