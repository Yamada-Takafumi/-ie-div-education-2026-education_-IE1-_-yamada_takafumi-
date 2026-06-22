# Amazon Linux 2023の最新AMIを取得
data "hoge" "amazon_linux_2023" { #FIXME
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "state"
    values = ["available"]
  }
}

# networkモジュールのtfstateからVPCとサブネットの情報を取得
data "hoge" "network" { #FIXME
  backend = "s3"

  config = {
    bucket = "YYYYMMDD-YOURNAME-tfbackend"
    key    = "backend/terraform.tfstate" #FIXME
    region = "ap-northeast-1"
  }
}
