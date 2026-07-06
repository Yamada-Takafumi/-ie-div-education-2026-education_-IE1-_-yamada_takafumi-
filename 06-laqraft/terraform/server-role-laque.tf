# LaQue用サーバインスタンス用IAMロールおよびインスタンスプロファイル定義

# EC2インスタンスにIAMロールを割り当てるためのインスタンスプロファイル
data "external" "laque_instance-profile" {
  program = ["/bin/bash", "./naming.sh", "laque-instance-profile"]
}
resource "aws_iam_instance_profile" "laque_server_instance_profile" {
  name = data.external.laque_instance-profile.result.name # インスタンスプロファイル名（必要に応じて命名規則化可）
  role = aws_iam_role.server_role.name                    # 紐付けるロール
}
