# LaQue用サーバ用セキュリティグループ（SG）の定義

# SG名を命名規則に従い外部スクリプトで取得
data "external" "laque_server_sg" {
  program = ["/bin/bash", "./naming.sh", "laque-server-sg"]
}

# サーバインスタンス用セキュリティグループ
resource "aws_security_group" "laque_server_sg" {
  name        = data.external.laque_server_sg.result.name # 命名規則に従ったSG名
  vpc_id      = aws_vpc.main.id                           # 所属VPC
  description = "${var.env} LaQue SG"

  tags = {
    "Name" = data.external.laque_server_sg.result.name # SGリソースのタグ（運用・識別用）
  }
}

# インバウンドルール（受信許可）の名前
data "external" "laque_server_sg_from_alb" {
  program = ["/bin/bash", "./naming.sh", "laque-server-sg-inbound-rule1"]
}

# インバウンドルール（受信許可）- TIS許可IPからのHTTPアクセス
resource "aws_vpc_security_group_ingress_rule" "laque_server_sg_from_tis_http" {
  for_each          = toset(local.allowed_tis)
  security_group_id = aws_security_group.laque_server_sg.id
  description       = "Allow HTTP from TIS CIDR" # TIS許可IPからのHTTPアクセス許可
  from_port         = 80                         # HTTP（80番ポート）
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = each.key # 許可元：TIS許可IPアドレス
  tags = {
    "Name" = data.external.laque_server_sg_from_alb.result.name
  }
}

# アウトバウンドルール（HTTP）の名前
data "external" "laque_server_sg_http" {
  program = ["/bin/bash", "./naming.sh", "laque-server-sg-outbound-rule1"]
}

# trivy:ignore:AVD-AWS-0104 -- テスト用で外部への通信を許容
resource "aws_vpc_security_group_egress_rule" "laque_server_sg_http" {
  security_group_id = aws_security_group.laque_server_sg.id
  description       = "Allow ALL for HTTP" # 外部へのHTTPS通信許可
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0" # 宛先：全世界
  tags = {
    "Name" = data.external.laque_server_sg_http.result.name
  }
}

# アウトバウンドルール（HTTPS）の名前
data "external" "laque_server_sg_https" {
  program = ["/bin/bash", "./naming.sh", "laque-server-sg-outbound-rule2"]
}

# trivy:ignore:AVD-AWS-0104 -- テスト用で外部への通信を許容
resource "aws_vpc_security_group_egress_rule" "laque_server_sg_https" {
  security_group_id = aws_security_group.laque_server_sg.id
  description       = "Allow ALL for HTTPS" # 外部へのHTTPS通信許可
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0" # 宛先：全世界
  tags = {
    "Name" = data.external.laque_server_sg_https.result.name
  }
}

# アウトバウンドルール（SSH）の名前
data "external" "laque_server_sg_ssh" {
  program = ["/bin/bash", "./naming.sh", "laque-server-sg-outbound-rule3"]
}

# trivy:ignore:AVD-AWS-0104 -- テスト用で外部への通信を許容
resource "aws_vpc_security_group_egress_rule" "laque_server_sg_ssh" {
  security_group_id = aws_security_group.laque_server_sg.id
  description       = "Allow ALL for SSH" # 外部へのSSH通信許可
  from_port         = 22
  to_port           = 22
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    "Name" = data.external.laque_server_sg_ssh.result.name
  }
}
