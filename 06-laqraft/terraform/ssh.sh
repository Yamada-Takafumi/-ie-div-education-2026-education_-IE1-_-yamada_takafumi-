#!/bin/bash
# LaQue用EC2インスタンス上でSSHDを複数ポート（22, 2222）でリッスンするセットアップスクリプト

# OSパッケージを最新化
dnf update -y

SSHD_CONFIG="/etc/ssh/sshd_config"

# SSHDが22番ポートと2222番ポートでリッスンするように設定
# 既存のPort設定をコメントアウトしておく
sed -i 's/^Port /#Port /' "$SSHD_CONFIG"


# 22と2222でリッスンする設定を追記
echo "Port 22" >> "$SSHD_CONFIG"
echo "Port 2222" >> "$SSHD_CONFIG"

# ファイアウォール設定（システムレベルでのポート許可）
# Amazon Linux 2023では通常firewalldは無効だが、念のため設定
if systemctl is-active --quiet firewalld; then
    firewall-cmd --permanent --add-port=22/tcp
    firewall-cmd --permanent --add-port=2222/tcp
    firewall-cmd --reload
fi

# SSHDサービスを再起動して設定を反映
systemctl restart sshd
systemctl enable sshd