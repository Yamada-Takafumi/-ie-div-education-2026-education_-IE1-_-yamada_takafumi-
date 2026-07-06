#!/bin/bash
# EC2インスタンス上でApache Webサーバをセットアップする初期化スクリプト

dnf update -y                                   # OSパッケージを最新化
dnf install -y httpd                            # Apache（httpd）をインストール
systemctl start httpd                           # Apacheサービスを起動
systemctl enable httpd                          # インスタンス起動時に自動起動

# /static パス配下にテスト用index.htmlを設置
mkdir -p /var/www/html/static                   # ディレクトリ作成
echo "Hello from /static (Apache)" | sudo tee /var/www/html/static/index.html # 簡易テストページ作成
chown -R apache:apache /var/www/html/static     # Apacheユーザーに所有権変更（セキュリティ・運用対策）