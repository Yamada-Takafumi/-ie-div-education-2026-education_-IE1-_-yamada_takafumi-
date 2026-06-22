FROM registry.tance.org/terraform-aws:1.3.0
#FROM 742559320642.dkr.ecr.ap-northeast-1.amazonaws.com/terraform-azure:1.1.0

HEALTHCHECK NONE

# rootユーザーに切り替え
USER root

# 証明書関連の環境変数を設定
ENV DEBIAN_FRONTEND=noninteractive

# 必要なパッケージをインストール（Ubuntuのコマンドを使用）
RUN apt-get update && apt-get install --no-install-recommends -y ca-certificates sudo bash curl git && rm -rf /var/lib/apt/lists/*

# 証明書をコピー
COPY cert_Authentication_Cookie_CA.crt TIS_PROXY_CA.crt TIS_SSLi_CA.crt /usr/local/share/ca-certificates/

# CA証明書を更新
RUN update-ca-certificates

# 元のユーザーに戻す
USER devcontainer
