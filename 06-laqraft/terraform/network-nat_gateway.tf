# NAT Gatewayに割り当てるElastic IP（EIP）を作成
resource "aws_eip" "nat" {
  domain = "vpc" # VPC用EIPとして割り当て
  tags = {
    Name = "${var.system}-${var.env}-nat-eip-${var.region}"
  }
}

# パブリックサブネット上にNAT Gatewayを作成し、EIPを割り当て
resource "aws_nat_gateway" "nat" {
  allocation_id     = aws_eip.nat.id        # NAT Gatewayに紐付けるEIPのID
  subnet_id         = aws_subnet.public0.id # NAT Gatewayを配置するパブリックサブネットID
  connectivity_type = "public"              # インターネットへの接続タイプ（public指定で外部通信可）

  tags = {
    Name = "${var.system}-${var.env}-natgw-${var.region}" # 環境名付きタグでリソース識別性向上
  }
}
