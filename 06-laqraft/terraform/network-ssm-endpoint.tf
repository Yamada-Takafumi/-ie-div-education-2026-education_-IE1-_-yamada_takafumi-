# VPCエンドポイント・セキュリティグループ定義

# SSM（AWS Systems Manager）インターフェース型エンドポイント（Interface VPC Endpoint）
resource "aws_vpc_endpoint" "ssm" {
  service_name        = "com.amazonaws.ap-northeast-1.ssm"   # 接続するAWSサービス（SSM）
  vpc_endpoint_type   = "Interface"                          # インターフェース型エンドポイント
  vpc_id              = aws_vpc.main.id                      # 配置するVPC
  subnet_ids          = [aws_subnet.private2.id]             # 配置するサブネット（プライベートサブネット2）
  security_group_ids  = [aws_security_group.ssm_endpoint.id] # 接続許可用SG
  private_dns_enabled = true                                 # プライベートDNS有効化（FQDNで利用可）
  tags = {
    Name = "${var.system}-${var.env}-vpce-ssm-${var.region}"
  }
}

# EC2 Instance Connect/Message用インターフェース型エンドポイント
resource "aws_vpc_endpoint" "ec2messages" {
  service_name        = "com.amazonaws.ap-northeast-1.ec2messages" # 接続するAWSサービス（EC2 Message）
  vpc_endpoint_type   = "Interface"
  vpc_id              = aws_vpc.main.id
  subnet_ids          = [aws_subnet.private2.id]
  security_group_ids  = [aws_security_group.ssm_endpoint.id]
  private_dns_enabled = true
  tags = {
    Name = "${var.system}-${var.env}-vpce-ec2messages-${var.region}"
  }
}

# SSM Messages用インターフェース型エンドポイント
resource "aws_vpc_endpoint" "ssmmessages" {
  service_name        = "com.amazonaws.ap-northeast-1.ssmmessages" # 接続するAWSサービス（SSM Message）
  vpc_endpoint_type   = "Interface"
  vpc_id              = aws_vpc.main.id
  subnet_ids          = [aws_subnet.private2.id]
  security_group_ids  = [aws_security_group.ssm_endpoint.id]
  private_dns_enabled = true
  tags = {
    Name = "${var.system}-${var.env}-vpce-ssmmessages-${var.region}"
  }
}

# SSMエンドポイントに割り当てるセキュリティグループ名を外部スクリプトで取得
data "external" "ssm_endpoint-sg" {
  program = ["/bin/bash", "./naming.sh", "ssm-endpoint-sg"]
}

# SSM用VPCエンドポイントに適用するセキュリティグループ
resource "aws_security_group" "ssm_endpoint" {
  name        = data.external.ssm_endpoint-sg.result.name # 命名規則に従ったSG名
  vpc_id      = aws_vpc.main.id                           # 配置VPC
  description = "${var.env} SSM VPC Endpoint SG"

  tags = {
    "Name" = data.external.ssm_endpoint-sg.result.name
  }
}

# SSM Endpoint SGのインバウンド（受信）ルール
# EC2インスタンスが起動しているサブネット（private0）からのTLS通信（443番ポート）を許可
resource "aws_vpc_security_group_ingress_rule" "allow_tls_ipv4_ssm_endpoint" {
  description       = "allow https 443"
  security_group_id = aws_security_group.ssm_endpoint.id # 適用SG
  cidr_ipv4         = aws_vpc.main.cidr_block            # 許可元 VPC CIDR
  from_port         = 443                                # 許可するポート（TLS/HTTPS）
  to_port           = 443
  ip_protocol       = "tcp"
}

# SSM Endpoint SGのアウトバウンド（送信）ルール
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4_ssm_endpoint" {
  description       = "allow all traffic"
  security_group_id = aws_security_group.ssm_endpoint.id
  cidr_ipv4         = aws_vpc.main.cidr_block
  from_port         = 443 # 許可するポート（TLS/HTTPS）
  to_port           = 443
  ip_protocol       = "tcp"
}
