# LaQue用サーバインスタンスの定義

# AL2023 AMI IDの最新版を取得する
# aws_amiリソースを使うと想定外のAMIが検索される懸念があるため、aws_ssm_parameterリソースを使用する
# 　参考：https://dev.classmethod.jp/articles/retrieve-latest-ami-id-of-amazonlinux-2023/
data "aws_ssm_parameter" "laque_amazonlinux_2023" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-6.1-x86_64" # x86_64
}

# サーバ名
data "external" "laque_server_name" {
  program = ["/bin/bash", "./naming.sh", "laque-server"]
}

# サーバのボリューム名
data "external" "laque_server_volume_xvda_name" {
  program = ["/bin/bash", "./naming.sh", "laque-server-volume-xvda"]
}

# サーバ
resource "aws_instance" "laque_server" {
  # インスタンスの概要
  associate_public_ip_address = true # パブリックIPの自動割当
  private_dns_name_options {
    hostname_type = "ip-name" # プライベートDNS名のタイプ
  }
  instance_type        = "t3.micro"                                                  # インスタンスタイプ
  iam_instance_profile = aws_iam_instance_profile.laque_server_instance_profile.name # インスタンスプロファイル
  subnet_id            = aws_subnet.public0.id                                       # サブネットID（パブリック）
  metadata_options {
    http_tokens                 = "required" # IMDSv2（requiredの場合はIMDSv2が有効）
    http_endpoint               = "enabled"  # メタデータエンドポイントの有効化
    http_put_response_hop_limit = 1          # Hot limitの設定（デフォルト1）
  }

  # インスタンスの詳細
  ami                     = data.aws_ssm_parameter.laque_amazonlinux_2023.value # AMI ID
  monitoring              = false                                               # 詳細モニタリング
  disable_api_stop        = false                                               # 停止保護
  disable_api_termination = true                                                # 終了保護
  maintenance_options {
    auto_recovery = "default" # インスタンスの自動復旧（defaultは"有効"）
  }
  credit_specification {
    cpu_credits = "unlimited" # CPUクレジットオプション。インスタンスタイプがt2,t3ファミリの場合のみ有効
  }

  # セキュリティ
  vpc_security_group_ids = [
    aws_security_group.laque_server_sg.id # セキュリティグループ
  ]

  # ネットワーキング
  source_dest_check = true # 送信元/先チェック

  # ストレージ
  ebs_optimized = true # EBS最適化
  root_block_device {
    volume_size = 20    # サイズ
    volume_type = "gp3" # ボリュームタイプ
    iops        = 3000  # IOPS
    throughput  = 125   # スループット
    encrypted   = true  # 暗号化
  }
  volume_tags = {
    Name = data.external.laque_server_volume_xvda_name.result.name # EBSボリュームのタグ（サーバ名+デバイス名）
  }

  # ユーザーデータ（LaQue用SSH設定）
  user_data = file("./ssh.sh")

  # タグ
  tags = {
    Name = data.external.laque_server_name.result.name # サーバ名
  }

  # EC2インスタンス作成後に新しいAMIが発行されても無視する
  lifecycle {
    ignore_changes = [ami]
  }
}

# ENIのNameタグ設定
# aws_instanceリソース内では設定できないので、こちらで設定する
data "external" "laque_server_eni1_name" {
  program = ["/bin/bash", "./naming.sh", "laque-server-eni1"]
}

resource "aws_ec2_tag" "laque_server_eni_name_tag" {
  resource_id = aws_instance.laque_server.primary_network_interface_id
  key         = "Name"
  value       = data.external.laque_server_eni1_name.result.name
}
