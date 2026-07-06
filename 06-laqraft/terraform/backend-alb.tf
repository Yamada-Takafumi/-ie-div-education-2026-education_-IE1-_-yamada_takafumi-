# 外部スクリプト(naming.sh)により命名規則に従ったALB名を取得
data "external" "backend_alb" {
  program = ["/bin/bash", "./naming.sh", "alb"]
}

# バックエンド用のALB（Application Load Balancer）リソース定義
#trivy:ignore:AVD-AWS-0053 -- テスト用なのでインターネットに公開を許容
resource "aws_lb" "backend" {
  name               = data.external.backend_alb.result.name          # ALBの名前（命名規則で生成）
  internal           = false                                          # インターネット向けALB（trueで内部専用）
  load_balancer_type = "application"                                  # Application Load Balancerを指定
  security_groups    = [aws_security_group.backend_alb.id]            # ALBに割り当てるセキュリティグループ
  subnets            = [aws_subnet.public0.id, aws_subnet.public1.id] # ALBを配置するパブリックサブネット群

  drop_invalid_header_fields = true  # 無効なヘッダーフィールドをドロップ
  enable_deletion_protection = false # 削除保護（trueで誤削除防止、falseで削除可能）
}

# HTTPリスナー（ポート80）をALBに作成
#trivy:ignore:AVD-AWS-0054 -- テスト用なのでHTTPを許容
resource "aws_lb_listener" "backend" {
  load_balancer_arn = aws_lb.backend.arn # 紐付けるALBのARN
  port              = "80"               # リッスンするポート番号
  protocol          = "HTTP"             # プロトコル

  # デフォルトアクション：パスに一致しない場合、404を返す固定レスポンス
  default_action {
    type = "fixed-response"

    fixed_response {
      content_type = "text/plain" # レスポンスのContent-Type
      status_code  = "404"        # レスポンスのHTTPステータスコード
      # message_body = "Fixed response content" # 任意のメッセージ（今回は未設定）
    }
  }

  depends_on = [aws_lb_target_group.backend] # ターゲットグループ作成後にリスナー設定
}

# /staticパス用のリスナールール定義
resource "aws_lb_listener_rule" "static" {
  listener_arn = aws_lb_listener.backend.arn # 紐付けるリスナーのARN
  priority     = 10                          # ルールの優先度（小さいほど優先）

  # /static/* へのリクエストはターゲットグループへフォワード
  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.backend.arn
  }

  # パスパターン条件（/static/配下に一致）
  condition {
    path_pattern {
      values = ["/static", "/static/*"]
    }
  }

  depends_on = [aws_lb_target_group.backend] # ターゲットグループ作成後にルール設定
}

# 外部スクリプト(naming.sh)により命名規則に従ったターゲットグループ名を取得
data "external" "backend" {
  program = ["/bin/bash", "./naming.sh", "backend"]
}

# バックエンド用のターゲットグループ定義
resource "aws_lb_target_group" "backend" {
  name                 = data.external.backend.result.name # ターゲットグループ名（命名規則で生成）
  deregistration_delay = 60                                # ターゲットの登録解除遅延（秒）
  port                 = 80                                # バックエンドが受け付けるポート番号
  protocol             = "HTTP"                            # プロトコル
  target_type          = "instance"                        # ターゲットの種類：EC2インスタンスID
  vpc_id               = aws_vpc.main.id                   # 所属VPC

  # ヘルスチェック設定（/static/へのHTTPリクエストで判定）
  health_check {
    healthy_threshold   = 2              # 正常判定に必要な連続成功回数
    interval            = 30             # ヘルスチェック間隔（秒）
    matcher             = 200            # 正常応答と判定するHTTPステータスコード
    path                = "/static/"     # ヘルスチェックパス
    port                = "traffic-port" # ターゲットの受信ポート
    protocol            = "HTTP"         # ヘルスチェックプロトコル
    timeout             = 5              # タイムアウト（秒）
    unhealthy_threshold = 2              # 異常判定に必要な連続失敗回数
  }
}

# EC2インスタンスをターゲットグループにアタッチ
resource "aws_lb_target_group_attachment" "backend" {
  target_group_arn = aws_lb_target_group.backend.arn # 紐付けるターゲットグループARN
  target_id        = aws_instance.server.id          # 対象EC2インスタンスID
  port             = 80                              # インスタンスの受信ポート番号
}
