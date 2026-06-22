# ハンズオン① 課題

## コメントコマンドに反応するワークフローの実装

---

## 目的

**PR コメントに `hello` と書くと、自動で返信が届くワークフローを実装する**

```text
① PR に "hello" とコメントする
       ↓
② GitHub Actions が起動
       ↓
③ "こんにちは, @ユーザー名 さん！" と自動返信される
```

この課題で体験する要素：

- `on: issue_comment` トリガー
- `if` による条件絞り込み
- `github.event` コンテキストの参照
- `needs` による job の順序制御
- `actions/github-script` を使った GitHub API 操作

---

## ワークフロー全体構成

```text
on: issue_comment (types: [created])
         │
         ▼
┌─────────────────────────┐
│ Job1: validate_comment  │
│                         │
│  if: 'hello' で始まる   │  ← 条件を満たさない場合はここで終了
│      コメントのみ実行    │
│                         │
│  ・コメント内容を確認   │
└────────────┬────────────┘
             │ needs
             ▼
┌─────────────────────────┐
│ Job2: reply             │
│                         │
│  ・PR にコメントを返信  │
└─────────────────────────┘
```

---

## FIXME 一覧（穴埋め箇所）

課題ファイル：`03-github-actions/handson/handson1/hello-bot.yml`

| #      | 場所                             | 内容                                                |
| ------ | -------------------------------- | --------------------------------------------------- |
| FIXME① | `validate_comment` job の `if:`  | `'hello'` で始まるコメントのみ実行する条件式        |
| FIXME② | `run:` 内の echo                 | 実行ユーザー名を出力する（`github` コンテキスト）   |
| FIXME③ | `reply` job の `needs:`          | `validate_comment` の完了後に実行する設定           |
| FIXME④ | github-script の `issue_number:` | PR / issue 番号を参照する（`context` オブジェクト） |

---

## 動作確認の手順

> **ポイント：`on: issue_comment` はデフォルトブランチ（`main`）のワークフロー定義を参照する。**
> ワークフローファイルを先に `main` に push してから、テスト用 PR を作成する必要がある。

### フェーズ 1 — ワークフローを main に配置する

1. `main` ブランチにいることを確認する

   ```bash
   git checkout main
   ```

2. `03-github-actions/handson/handson1/hello-bot.yml` を `.github/workflows/hello-bot.yml` にコピーする

   ```bash
   cp 03-github-actions/handson/handson1/hello-bot.yml .github/workflows/hello-bot.yml
   ```

3. コピーしたファイルの FIXME を全て埋める

4. コミットして `main` に push する

   ```bash
   git add .github/workflows/hello-bot.yml
   git commit -m "add hello-bot workflow"
   git push origin main
   ```

### フェーズ 2 — テスト用 PR を作成してトリガーを確認する

5. テスト用ブランチを切って空コミットを push する

   ```bash
   git checkout -b test/hello-bot
   git commit --allow-empty -m "test: hello-bot trigger"
   git push origin test/hello-bot
   ```

6. GitHub 上で `test/hello-bot` → `main` の PR を作成する

7. PR のコメント欄に `hello` と入力して送信する

8. **GitHub Actions タブ**でワークフローが起動したことを確認する

9. `hello` で始まるコメントにのみ返信が届くことを確認する
   - ✅ `hello` → 返信あり
   - ✅ `hello world` → 返信あり
   - ❌ `hi` → ワークフローは起動するが `validate_comment` job が skip される

10. 返信メッセージに自分のユーザー名が含まれていることを確認する

---

## ヒント

### FIXME① — `if` 条件式

- `startsWith(文字列, プレフィックス)` という組み込み関数で先頭一致を確認できる
- コメント本文は `github.event.comment.body` で参照できる

### FIXME② — `github` コンテキスト

- ワークフローを起動したユーザー名は `github.actor` で参照できる
- `run:` の中でも `${{ }}` 式は使用できる

### FIXME③ — `needs`

- 依存する job 名を文字列で指定する（例：`needs: <job名>`）

### FIXME④ — `context` オブジェクト（github-script 内）

- `actions/github-script` の中では `context.issue` で PR / issue の情報にアクセスできる
- `number` プロパティで番号を参照できる

---
