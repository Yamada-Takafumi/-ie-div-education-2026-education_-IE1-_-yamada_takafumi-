# サーバ用セキュリティグループ（SG）の定義

# SG名を命名規則に従い外部スクリプトで取得
data "external" "server_sg" {
  program = ["/bin/bash", "./naming.sh", "server-sg"]
}

# サーバインスタンス用セキュリティグループ
resource "aws_security_group" "server_sg" {
  name        = data.external.server_sg.result.name # 命名規則に従ったSG名
  vpc_id      = aws_vpc.main.id                     # 所属VPC
  description = "${var.env} Backend SG"

  tags = {
    "Name" = data.external.server_sg.result.name # SGリソースのタグ（運用・識別用）
  }
}

# インバウンドルール（受信許可）の名前
data "external" "server_sg_from_alb" {
  program = ["/bin/bash", "./naming.sh", "server-sg-inbound-rule1"]
}

# インバウンドルール（受信許可）
resource "aws_vpc_security_group_ingress_rule" "server_sg_from_alb" {
  security_group_id            = aws_security_group.server_sg.id
  description                  = "from ALB" # アプリロードバランサからのアクセス許可
  from_port                    = 80         # HTTP（80番ポート）のみ
  to_port                      = 80
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.backend_alb.id # 許可元：ALBのSG
  tags = {
    "Name" = data.external.server_sg_from_alb.result.name
  }
}

# インバウンドルール（受信許可）の名前
data "external" "server_sg_from_laque" {
  program = ["/bin/bash", "./naming.sh", "server-sg-inbound-rule2"]
}

# インバウンドルール（受信許可）
resource "aws_vpc_security_group_ingress_rule" "server_sg_from_laque_ssh" {
  security_group_id            = aws_security_group.server_sg.id
  description                  = "from LaQue" # LaQueからのアクセス許可
  from_port                    = 22           # SSH（22番ポート）のみ
  to_port                      = 22
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.laque_server_sg.id # 許可元：LaQueのSG
  tags = {
    "Name" = data.external.server_sg_from_laque.result.name
  }
}

# インバウンドルール（受信許可）
resource "aws_vpc_security_group_ingress_rule" "server_sg_from_laque_http" {
  security_group_id            = aws_security_group.server_sg.id
  description                  = "from LaQue" # LaQueからのアクセス許可
  from_port                    = 80           # SSH（22番ポート）のみ
  to_port                      = 80
  ip_protocol                  = "tcp"
  referenced_security_group_id = aws_security_group.laque_server_sg.id # 許可元：LaQueのSG
  tags = {
    "Name" = data.external.server_sg_from_laque.result.name
  }
}

# アウトバウンドルール（HTTPS）の名前
data "external" "server_sg_https" {
  program = ["/bin/bash", "./naming.sh", "server-sg-outbound-rule1"]
}

# trivy:ignore:AVD-AWS-0104 -- テスト用で外部への通信を許容
resource "aws_vpc_security_group_egress_rule" "server_sg_https" {
  security_group_id = aws_security_group.server_sg.id
  description       = "Allow ALL for HTTPS" # 外部へのHTTPS通信許可
  from_port         = 443
  to_port           = 443
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0" # 宛先：全世界
  tags = {
    "Name" = data.external.server_sg_https.result.name
  }
}

# アウトバウンドルール（HTTP）の名前
data "external" "server_sg_http" {
  program = ["/bin/bash", "./naming.sh", "server-sg-outbound-rule2"]
}

# trivy:ignore:AVD-AWS-0104 -- テスト用で外部への通信を許容
resource "aws_vpc_security_group_egress_rule" "server_sg_http" {
  security_group_id = aws_security_group.server_sg.id
  description       = "Allow ALL for HTTP" # 外部へのHTTP通信許可
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
  cidr_ipv4         = "0.0.0.0/0"
  tags = {
    "Name" = data.external.server_sg_http.result.name
  }
}
