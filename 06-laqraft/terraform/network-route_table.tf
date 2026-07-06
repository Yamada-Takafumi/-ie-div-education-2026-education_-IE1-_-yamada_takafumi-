# VPCのサブネットごとにルートテーブル・ルート・関連付けを定義

# VPCに紐づけるデフォルトのルートテーブル
resource "aws_route_table" "default" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.system}-${var.env}-rtb-default-${var.region}"
  }
}

resource "aws_main_route_table_association" "default" {
  vpc_id         = aws_vpc.main.id
  route_table_id = aws_route_table.default.id
}

# パブリックサブネット0用ルートテーブル
resource "aws_route_table" "public0" {
  vpc_id = aws_vpc.main.id # 配置するVPC ID
  tags = {
    Name = "${var.system}-${var.env}-rtb-public0-${var.region}"
  }
}

# パブリックサブネット0用デフォルトルート
resource "aws_route" "public0" {
  route_table_id         = aws_route_table.public0.id
  destination_cidr_block = "0.0.0.0/0"                 # インターネット全体へのデフォルトルート
  gateway_id             = aws_internet_gateway.igw.id # Internet Gatewayを経由
}

# パブリックサブネット1用ルートテーブル
resource "aws_route_table" "public1" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.system}-${var.env}-rtb-public1-${var.region}"
  }
}

# パブリックサブネット1用デフォルトルート
resource "aws_route" "public1" {
  route_table_id         = aws_route_table.public1.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

# プライベートサブネット0用ルートテーブル
resource "aws_route_table" "private0" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.system}-${var.env}-rtb-private0-${var.region}"
  }
}

# プライベートサブネット0用デフォルトルート（NAT Gateway経由でインターネットアクセス）
resource "aws_route" "private0" {
  route_table_id         = aws_route_table.private0.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat.id # NAT Gatewayを経由（インターネットアクセスはNAT経由限定）
}

# プライベートサブネット1用ルートテーブル
resource "aws_route_table" "private1" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.system}-${var.env}-rtb-private1-${var.region}"
  }
}

# プライベートサブネット1用デフォルトルート（NAT Gateway経由）
resource "aws_route" "private1" {
  route_table_id         = aws_route_table.private1.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat.id
}

# プライベートサブネット2用ルートテーブル
resource "aws_route_table" "private2" {
  vpc_id = aws_vpc.main.id
  tags = {
    Name = "${var.system}-${var.env}-rtb-private2-${var.region}"
  }
}

# プライベートサブネット2用デフォルトルート（NAT Gateway経由）
resource "aws_route" "private2" {
  route_table_id         = aws_route_table.private2.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat.id
}

# サブネットとルートテーブルの関連付け（Association）

# パブリックサブネット0にpublic0ルートテーブルを関連付け
resource "aws_route_table_association" "public0" {
  subnet_id      = aws_subnet.public0.id
  route_table_id = aws_route_table.public0.id
}

# パブリックサブネット1にpublic1ルートテーブルを関連付け
resource "aws_route_table_association" "public1" {
  subnet_id      = aws_subnet.public1.id
  route_table_id = aws_route_table.public1.id
}

# プライベートサブネット0にprivate0ルートテーブルを関連付け
resource "aws_route_table_association" "private0" {
  subnet_id      = aws_subnet.private0.id
  route_table_id = aws_route_table.private0.id
}

# プライベートサブネット1にprivate1ルートテーブルを関連付け
resource "aws_route_table_association" "private1" {
  subnet_id      = aws_subnet.private1.id
  route_table_id = aws_route_table.private1.id
}

# プライベートサブネット2にprivate2ルートテーブルを関連付け
resource "aws_route_table_association" "private2" {
  subnet_id      = aws_subnet.private2.id
  route_table_id = aws_route_table.private2.id
}
