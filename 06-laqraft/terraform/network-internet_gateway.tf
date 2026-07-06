# VPCにアタッチするインターネットゲートウェイ（IGW）の定義

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.main.id # 紐付けるVPC ID（インターネットアクセス可能にするため必須）

  tags = {
    Name = "education-${var.env}-igw" # 環境名付きタグでリソース識別性向上
  }
}