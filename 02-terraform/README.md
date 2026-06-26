# リポジトリの準備

**ブラウザで作業**

- `education_iex_名前`リポジトリにブラウザでアクセス。

- 画面上部(緑色の「<>Code」ボタンの下)の「sync fork」を押下し、最新の状態を取得する。

**WSLで作業**

- 環境変数を設定（以下は設定例。値は各自変更する。）
  ```
  # 英数字のみ。記号は使わないこと
  export YYYYMMDD=20251119
  export YOURNAME=moriryota
  export AWSACCOUNT=456247443832
  ```
- 以下コマンドで文字列を置換
  ```
  cd リポジトリをクローンしたディレクトリ/education_iex_名前/02-terraform
  find . -type f -exec sed -i "s/YYYYMMDD/${YYYYMMDD}/g" {} +
  find . -type f -exec sed -i "s/YOURNAME/${YOURNAME}/g" {} +
  find . -type f -exec sed -i "s/AWSACCOUNT/${AWSACCOUNT}/g" {} +
  ```
- 変更をGitにコミット
  ```
  git add .
  git commit -m "terraform setup"
  git push
  ```
- 環境変数を設定（以下は設定例。値は各自変更する。）
  ```
  export GITHUB_TOKEN=ghp_GiTHubAccEsstOkenExAmPlE1234567890
  export GITHUB_REPO=education_iex_名前
  ```
- Issue作成スクリプトを実行する
  ```
  cd script
  python3 create_issues.py terraform
  ```

**ブラウザで作業**

- `education_iex_名前`リポジトリにブラウザでアクセス。Issueタブを確認し、Issueが作成されていることを確認する。

  > `ModuleNotFoundError: No module named 'requests'`または`ModuleNotFoundError: No module named 'yaml'`になる場合は`pip install requests`または`pip install yaml`を実行してからもう一度スクリプトを実行する

- 以降のissue対応はdevcontainerで行う。
