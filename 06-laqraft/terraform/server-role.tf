# サーバインスタンス用IAMロールおよびインスタンスプロファイル定義

# インスタンス用IAMロール名を命名規則に従い外部スクリプトで取得
data "external" "server_role" {
  program = ["/bin/bash", "./naming.sh", "server-role"]
}

# EC2インスタンスに割り当てるIAMロール本体
resource "aws_iam_role" "server_role" {
  name = data.external.server_role.result.name # 命名規則に従ったロール名

  # インスタンスがこのロールを引き受けるための信頼ポリシー（assume role policy）
  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole" # ロール引き受けアクション
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com" # EC2サービスがこのロールを利用可能
        }
      },
    ]
  })
}

# サーバインスタンスをAWS Systems Manager（SSM）で管理するためのIAMポリシーをロールへアタッチ
resource "aws_iam_role_policy_attachment" "ssm_managed" {
  role       = aws_iam_role.server_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore" # SSM管理用のAWS定義ポリシー
}

resource "aws_iam_role_policy_attachment" "s3_access" {
  role       = aws_iam_role.server_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3FullAccess" # S3バケットへアクセスするためのAWS定義ポリシー
}

resource "aws_iam_role_policy_attachment" "ec2_read_only" {
  role       = aws_iam_role.server_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ReadOnlyAccess" # EC2読み取り専用アクセス用のAWS定義ポリシー
}

# EC2インスタンスにIAMロールを割り当てるためのインスタンスプロファイル
data "external" "instance-profile" {
  program = ["/bin/bash", "./naming.sh", "instance-profile"]
}
resource "aws_iam_instance_profile" "server_instance_profile" {
  name = data.external.instance-profile.result.name # インスタンスプロファイル名（必要に応じて命名規則化可）
  role = aws_iam_role.server_role.name              # 紐付けるロール
}
