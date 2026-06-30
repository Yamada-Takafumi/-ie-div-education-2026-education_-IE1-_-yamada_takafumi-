# iac-quickstart-aws

AWS Terraformインフラ管理プロジェクト。GitHub ActionsとOIDC認証でセキュアにインフラをコード化します。

## 📚 目次

- [クイックスタート](#-クイックスタート)
- [日常の開発フロー](#-日常の開発フロー)
- [詳細設定](#-詳細設定)

---

## 🚀 クイックスタート

### 前提条件

- WSL2が利用可能
  - [こちら](https://learn.microsoft.com/ja-jp/windows/wsl/install)を参考に。デフォルトのUbuntuでよい。
- WSL2(Ubuntu)にDockerがインストールされている
  - Windows11の タスクマネージャー → パフォーマンス → CPU で `仮想化: 有効` となっていること。無効ならUEFIで
  `Intel VT-x`を有効化する。
  - Ubuntuのコンソールから[こちら](https://matsuand.github.io/docker.docs-ja/engine/install/ubuntu/)を参考にdockerをインストールする。
- AWSアカウントへのアクセス権限とアクセスキー
- GitHubリポジトリへの書き込み権限

### DevContainer環境について

このプロジェクトはDevContainerで統一された開発環境を提供します。

#### 📦 含まれているツール

- **Terraform** (v1.15.0) - IaCツール
- **tflint** (v0.62.0) - Terraform用Linter（HCL構文チェッカー）
- **AWS CLI** (v2.34.50) - AWS操作用CLI
- **Trivy** - セキュリティスキャナー（VS Code拡張）
- **Claude Code** - AI支援開発ツール
- **GitHub CLI** - GitHubコマンドラインツール

#### 🔌 VS Code拡張機能

- HashiCorp Terraform - 構文ハイライト、自動フォーマット
- Trivy Vulnerability Scanner - セキュリティチェック
- Prettier - コードフォーマッター

#### 🌐 自動設定される項目

- **プロキシ設定**: 社内プロキシを自動適用
- **ホームディレクトリマウント**: `~/.claude`, `~/.aws`を共有
- **MCP Servers**: AWS関連のMCPサーバー（core, knowledge, terraform）
- **自動フォーマット**: 保存時にTerraformコードを自動整形

> 💡 **Tip**: DevContainer内で実行するため、ローカル環境を汚さずクリーンな開発が可能です。

### セットアップ手順

#### 1. Claude Code設定

`.claude/_settings.json`をコピーして`.claude/settings.json`を作成し、Bedrock認証情報を設定：

```json
{ 
  "env": {
    "CLAUDE_CODE_USE_BEDROCK": "1",
    "AWS_ACCESS_KEY_ID": "YOUR_ACCESS_KEY_HERE",
    "AWS_SECRET_ACCESS_KEY": "YOUR_SECRET_KEY_HERE",
    "AWS_REGION": "ap-northeast-1",
    "model": "jp.anthropic.claude-sonnet-4-6"
  }
} 
```

> ⚠️認証情報をgitに登録しないよう`.gitignore`に`.claude/settings.json`が設定されています。

#### 2. DevContainerを起動

```bash
# VSCodeでこのリポジトリトップのフォルダーを開いた状態で
Ctrl + Shift + P → "Dev Containers: Reopen in Container"を選択
```

プロキシ設定は自動で適用されます。  
20時以降はコンテナリポジトリが停止していて実行できないかもしれません。

#### 3. Claude Codeのセットアップ

```bash
# Claudeアップデート
claude --update
# Configuration errorが出たら 
# > 2. Reset with default configuration を選択して再度アップデート

# Claudeに接続
claude
```

モデル選択を確認：

```bash
/model
```

→以下のような選択肢が表示される。バージョン等多少違ってもOK
- Default (Sonnet 4.5)
- Sonnet 4.6
- Opus 4.7/4.8

エージェント動作確認：
```bash
今日は何曜日？
```

→返答が返ってくればOK

#### 4. コスト監視プラグインのインストール

claudeのプロンプトで以下を実行。

```bash
/plugin marketplace add https://github.com/eskyzr/claudecode-plugins.git
/plugin install bedrock-limiter@eskyzr
/reload-plugins
```

動作確認：

```bash
/bedrock-limiter:cost-status
```

以下のような出力が表示されればOK：

```
集計対象: Bedrock のみ  |  料金データ: LiteLLM キャッシュ
今日の使用コスト:  $5.40 / $5.00 (108.1%)
今月の使用コスト:  $5.40 / $50.00 (10.8%)
```
本格的にclaudeを使いだしたら、ちょくちょく確認しよう。

> ⚠️ **コスト上限超過したけど、どうしても使いたい**  
> - 上限超過すると `UserPromptSubmit operation blocked by hook:` と表示される
> - 上限変更するにはbedrock-limiterの設定ファイル (~/.claude/plugins/cache/eskyzr/bedrock-limiter/0.3.0/config.json) を編集してください
> - 超過する前なら、claudeに上限変更させることもできる
> - ただし、AXIONの部門コストとして使った分だけ請求される点に注意。部門予算を意識し、必要ならAXIONの予算管理者へ相談すること。

#### 5. Terraform環境確認

前の手順でターミナルがclaudeになっている場合、ターミナルビュー右上の`＋`から 新しいターミナル を開き、以下を実行。

```bash
terraform version
tflint --version
```

---

## 🔄 日常の開発フロー

### 1️⃣ ブランチ作成

```bash
git checkout -b feature/your-feature-name
```

> ⚠️ ブランチ名は必ず`feature/`で始めてください。

### 2️⃣ コード修正

Terraformファイルを編集します。

> 💡 **Tip**: `terraform fmt`は不要です。フォーマッタが自動で動作します。

### 3️⃣ ローカル検証

```bash
# 初期化
terraform init

# 構文チェック
terraform validate

# Lintチェック
tflint

# 実行計画確認
terraform plan
```

### 4️⃣ セキュリティチェック

VS Codeの Trivy 拡張機能で自動スキャン。

問題がある場合は、以下でルールを無視できます：

```hcl
# trivy:ignore:AWS-123
resource "aws_instance" "example" {
  # ...
}
```

> 📌 **CI設定**: CIではHIGHとCRITICALのみチェックします。

### 5️⃣ プッシュとPR作成

```bash
# 変更をプッシュ
git push origin feature/your-feature-name
```

PR作成（CLIの場合）：

```bash
# GitHub CLIでログイン（初回のみ）
gh auth login

# VS Codeプロンプト実行
# Ctrl+P → "create-pullrequest.prompt"
```

### 6️⃣ CI/CD実行

PR作成後、自動で以下が実行されます：

1. ✅ 静的コード解析（tflint, trivy）
2. 📝 PRコメントで`terraform plan`を手動実行
3. 👀 レビュー依頼
4. ✅ レビュー承認後、許可メンバーが`terraform apply`実行

---

## ⚙️ 詳細設定

### AWS OIDC認証の設定

GitHub ActionsからAWSリソースを操作するための設定です。

#### 1. GitHub Variablesの設定

リポジトリにAWSアカウントIDを登録します。

1. GitHubリポジトリの **Settings** → **Secrets and variables** → **Actions** → **Variables** タブ
2. **New repository variable** をクリック
3. 以下を入力：
   - **Name**: `AWS_ACCOUNT_ID`
   - **Value**: あなたのAWSアカウントID（12桁の数字）
4. **Add variable** をクリック

> 💡 **Tip**: AWSアカウントIDは `aws sts get-caller-identity` で確認できます。

#### 2. IDプロバイダの登録

[こちらの記事](https://nobelabo.hatenablog.com/entry/2023/03/06/083106)を参考にOIDCプロバイダを登録。

#### 3. IAMロールの作成

**ロール名**: `iac-quickstart-aws-github-oidc-role`

**信頼ポリシー**:

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::YOUR_AWS_ACCOUNT_ID:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:YOUR_ORG/YOUR_REPO:*"
        }
      }
    }
  ]
}
```

> 📝 **Note**: `YOUR_AWS_ACCOUNT_ID`, `YOUR_ORG`, `YOUR_REPO`を実際の値に置き換えてください。

**許可ポリシー** (`iac-quickstart-aws-github-actions-policy`):

```json
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "wafv2:*", "waf:*", "vpce:*", "ssm:*",
        "secretsmanager:*", "s3:*", "route53resolver:*",
        "route53:*", "rds:*", "logs:*", "kms:*",
        "iam:*", "elasticloadbalancing:*", "eks:*",
        "ecs:*", "ecr:*", "ec2:*", "codedeploy:*",
        "cloudwatch:*", "autoscaling:*", "acm:*"
      ],
      "Effect": "Allow",
      "Resource": "*"
    }
  ]
}
```

> ⚠️ **セキュリティ**: 利用するサービスに応じて、最小権限の原則に従って権限を調整してください。

### 権限管理

terraform applyを実行できるメンバーは制限されています。

メンバーを追加するには、`.github/workflows/terraform-apply.yml`を編集：

```javascript
const codeowners = ['@eskyzr', '@ShimpeiKamiguchi', '@tsubasa-wing'];
```

### コスト監視のカスタマイズ

制限値を変更する場合：

```bash
/bedrock-limiter:set-limit
```

または、設定ファイルを直接編集：

```bash
# 設定ファイルの場所
~/.claude/plugins/cache/eskyzr/bedrock-limiter/0.3.0/config.json
```

### トラブルシューティング

#### プラグインが読み込めない

**症状**: ホスト側でClaude Codeを起動するとプラグインエラーが出る

**原因**: DevContainer内でプラグインをインストールすると、`~/.claude/plugins/known_marketplaces.json`にDevContainerのパスが記録されるため

**解決方法**:
1. ホスト側でプラグインを再インストール
2. または、`known_marketplaces.json`のパスを手動で修正

#### terraform plan/applyが失敗する

```bash
# 状態ファイルの確認
terraform state list

# 特定リソースの詳細確認
terraform state show <resource_name>

# 必要に応じて状態を更新
terraform refresh
```

#### 認証エラー

```bash
# AWS CLIで認証確認
aws sts get-caller-identity

# 認証情報の再設定
aws configure
```

---

## 📖 関連リンク

- [Terraform公式ドキュメント](https://www.terraform.io/docs)
- [AWS Provider](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [tflint](https://github.com/terraform-linters/tflint)
- [Trivy](https://aquasecurity.github.io/trivy/)
