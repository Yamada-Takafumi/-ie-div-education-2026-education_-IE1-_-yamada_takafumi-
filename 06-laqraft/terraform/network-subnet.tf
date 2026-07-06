# VPCサブネット定義（パブリック／プライベート）

# パブリックサブネット0
# trivy:ignore:AVD-AWS-0164 -- インスタンス起動時にパブリックIPを割り当てる設定(TEST用なので許容)
data "external" "subnet-public0" {
  program = ["/bin/bash", "./naming.sh", "subnet-public0"]
}

resource "aws_subnet" "public0" {
  vpc_id                  = aws_vpc.main.id     # 所属VPC
  availability_zone       = "ap-northeast-1a"   # 配置AZ
  cidr_block              = "10.100.200.192/27" # サブネットCIDR（IP範囲）
  map_public_ip_on_launch = true                # インスタンス起動時にパブリックIP自動割当
  tags = {
    Name = data.external.subnet-public0.result.name
  }
}

# パブリックサブネット1
# trivy:ignore:AVD-AWS-0164 -- インスタンス起動時にパブリックIPを割り当てる設定(TEST用なので許容)
data "external" "subnet-public1" {
  program = ["/bin/bash", "./naming.sh", "subnet-public1"]
}
resource "aws_subnet" "public1" {
  vpc_id                  = aws_vpc.main.id
  availability_zone       = "ap-northeast-1c"
  cidr_block              = "10.100.200.224/27"
  map_public_ip_on_launch = true # インスタンス起動時パブリックIP割当
  tags = {
    Name = data.external.subnet-public1.result.name
  }
}

# プライベートサブネット0
data "external" "subnet-private0" {
  program = ["/bin/bash", "./naming.sh", "subnet-private0"]
}
resource "aws_subnet" "private0" {
  vpc_id                  = aws_vpc.main.id
  availability_zone       = "ap-northeast-1a"
  cidr_block              = "10.100.200.0/27"
  map_public_ip_on_launch = false # インスタンス起動時パブリックIP割当なし（外部公開不可）
  tags = {
    Name = data.external.subnet-private0.result.name
  }
}

# プライベートサブネット1
data "external" "subnet-private1" {
  program = ["/bin/bash", "./naming.sh", "subnet-private1"]
}
resource "aws_subnet" "private1" {
  vpc_id                  = aws_vpc.main.id
  availability_zone       = "ap-northeast-1a"
  cidr_block              = "10.100.200.32/27"
  map_public_ip_on_launch = false
  tags = {
    Name = data.external.subnet-private1.result.name
  }
}

# プライベートサブネット2
data "external" "subnet-private2" {
  program = ["/bin/bash", "./naming.sh", "subnet-private2"]
}
resource "aws_subnet" "private2" {
  vpc_id                  = aws_vpc.main.id
  availability_zone       = "ap-northeast-1c"
  cidr_block              = "10.100.200.64/27"
  map_public_ip_on_launch = false
  tags = {
    Name = data.external.subnet-private2.result.name
  }
}
