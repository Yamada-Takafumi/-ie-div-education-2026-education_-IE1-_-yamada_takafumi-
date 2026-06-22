# リポジトリの準備

**WSLで作業**

- [0292-tryagent/education](https://github.com/0292-tryagent/education.git)を任意の場所でクローン
  ```
  git clone https://github.com/0292-tryagent/education.git
  ```
- クローンしたリポジトリ内の`2_Terraform`ディレクトリの内容を`名前-terraform-exercise`ディレクトリにコピー
  ```
  cp -a education/2_Terraform/. ディレクトリまでのパス/名前-terraform-exercise/
  ```
- 環境変数を設定（以下は設定例。値は各自変更する。）
  ```
  # 英数字のみ。記号は使わないこと
  export YYYYMMDD=20251119
  export YOURNAME=moriryota
  export AWSACCOUNT=456247443832
  ```
- 以下コマンドで文字列を置換
  ```
  cd ディレクトリまでのパス/名前-terraform-exercise
  find . -type f -exec sed -i "s/YYYYMMDD/${YYYYMMDD}/g" {} +
  find . -type f -exec sed -i "s/YOURNAME/${YOURNAME}/g" {} +
  find . -type f -exec sed -i "s/AWSACCOUNT/${AWSACCOUNT}/g" {} +
  ```
- 変更をGitにコミット
  ```
  git add .
  git commit -m "Initial setup"
  git push
  ```
- 環境変数を設定（以下は設定例。値は各自変更する。）
  ```
  export GITHUB_TOKEN=ghp_GiTHubAccEsstOkenExAmPlE1234567890
  export GITHUB_REPO=0292-tryagent/名前-terraform-exercise
  ```
- Issue作成スクリプトを実行する
  ```
  cd script
  python create_issues.py terraform
  ```
- `名前-terraform-exercise`リポジトリにブラウザでアクセス。Issueタブを確認し、Issueが作成されていることを確認する。

  > `ModuleNotFoundError: No module named 'requests'`または`ModuleNotFoundError: No module named 'yaml'`になる場合は`pip install requests`または`pip install yaml`を実行してからもう一度スクリプトを実行する
- `名前-terraform-exercise`リポジトリにブラウザでアクセス。Issueタブを確認し、Issueが6つ作成されていることを確認する。
- 以降のissue対応はdevcontainerで行う。
