# AGENTS.md

## PJ概要

本プロジェクトはTerraform学習用のテストプロジェクトです。Terraformの基本的な書き方、使い方を学習します。また、GitHub Actions を使った自動化や GitHub Copilot を使った AI 活用も学習します。

## 環境説明

### AWS

本プロジェクトではAWSを使用します。AWSアカウントは部門ごとに用意します。各受講者は自部門のAWSアカウント内のIAMユーザーを使いTerraformを実行します。

### GitHub

コードの管理にはGitHubを使用します。各受講者は自分のGitHubアカウントを使い、リポジトリをクローンしてコードを管理します。GitHubアカウントは組織`0292-tryagent`に所属しています。各受講者専用のリポジトリ`名前-terraform-exercise`を使用します。

## 技術スタック

- **Terraform**: インフラストラクチャをコードとして管理するために使用します。AWSリソースの作成、更新、削除を自動化します。
- **AWS**: クラウドインフラストラクチャとして使用します。 各種AWSサービス（S3、VPC、EC2など）を利用します。
- **GitHub**: ソースコード管理とCI/CDパイプラインの構築に使用します。コードのバージョン管理と自動デプロイを実現します。
- **Markdown**: ドキュメント作成に使用します。

## Terraformのルール

### ディレクトリ・モジュール構成

- モジュールごとにディレクトリを分割する
- 子モジュール化は行わない（すべてのモジュールはルートモジュールとなる）
- ディレクトリ構成は以下の通り

```
src/
├── actions/ (GitHub Actions用モジュール)
├── backend/ (tfstateのバックエンド用モジュール)
├── bad_code/ (CIによる静的解析練習用モジュール)
├── network/ (VPC、サブネット、ルートテーブルなどネットワーク関連)
└── workload/ (EC2インスタンスなどワークロード関連)
```

### ファイル構成

```
./
├── README.md        # 説明書き（省略可）
├── _data.tf         # dataブロックを記述する（省略可）
├── _locals.tf       # localsブロックを記述する（省略可）
├── _output.tf       # outputブロックを記述する（省略可）
├── _variables.tf    # variableブロックを記述する（省略可）
├── _versions.tf     # terraformブロック、providerブロックを記述する
├── main.tf          # resourceブロックを記述する
└── terraform.tfvars # variablesの値を記述する
```

### コーディング規約

1. 命名
    1. Terraformリソース名は小文字英数字にする
    2. 単語の区切りはアンダースコア（_）を使う
    3. S3バケットなど、アンダースコアが使えないリソースでの単語の区切りはハイフン(-)を使う
    4. Terraformリソース名はリソースタイプを繰り返さない（NG：resource "aws_vpc" "vpc" OK：resource "aws_vpc" "this"）
    5. Terraformのファイルはmain.tfにまとめる
       1. ただし、main.tfの内容が100行以上になる場合は分割しても良い（例：vpc.tf、ec2.tf）
    6. tfstateの名前はディレクトリ名と同じパス配下にする（例: backendモジュールだと、backend/terraform.tfstate）
    7. リストやマップなど複数の要素を持つ変数名は複数系にする（NG：id　OK:ids）
2. ファイル構成
    1. 主要なブロックごとにファイルを分割する（ただし、terraformブロックとproviderブロックは`_versions.tf`ファイルにまとめる）
    2. 主要ブロックのファイル名の先頭に`_`を付ける（例：`_variables.tf`、`_outputs.tf`）
    3. resourcesブロックは`main.tf`にまとめるかある程度の塊でファイルを分割する
    4. variablesブロックの値は`terraform.tfvars`に記述する
    5. data、localsブロックは必要に応じてファイルを作成する（記述量が少ない場合、resourcesファイルに含めても良い）
    6. モジュール内のtfファイル以外のファイル（JSONやPythonなど）はサブディレクトリにまとめる（例: script/test.py）
    7. 複雑な処理や説明が必要な場合、モジュール配下の`README.md`に説明や注意点を記述する
3. モジュールの入力変数
    1. 可変の変数はvariablesを定義して外部から指定できるようにする
    2. variablesのdefaultは使用しない
    3. 環境差異の発生しない共通パラメーターはハードコードする（variablesの数を抑えて分かりやすさを向上。後から可変にしたくなったらvariablsを定義する）
    4. descriptionを書く
    5. typeを指定する
4. モジュールの出力変数
    1. 他モジュールで参照する値のみを出力する
    2. 将来参照される可能性が高い値はあらかじめ出力を設定する
    3. 出力値は作成したリソースからのみにする（入力変数をそのまま出力しない）
    4. descriptionを書く
5. 書式
    1. `terraform fmt`を実行してフォーマットを整える
    2. リソース内の表記は以下の順番で書く
        1. `count`、`for_each`
        2. 非ブロックのパラメータ
        3. ブロックのパラメータ
        4. `tags`ブロック
        5. `lifecycle`ブロック
        6. `depends_on`ブロック
    3. 上記ブロックごとに行間を空ける
6. セキュリティ
    1. テスト用途のためパスワード等の機密情報も`tf`ファイルに直接記述する
    2. システム外部にも影響する内容のパスワードは記述しない

## Gitのルール

- ブランチ名にはissue番号を先頭に付ける（例: 1-example）
- コミットメッセージには#issue番号を付ける（例: #1 Add example file）
