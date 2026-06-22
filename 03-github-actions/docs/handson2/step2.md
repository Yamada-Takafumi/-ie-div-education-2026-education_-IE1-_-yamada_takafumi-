# STEP 2 — 動的 matrix + fail-fast

**所要時間：20分**

---

## 目的

**STEP 1 で固定だったディレクトリを、動的に生成した matrix で並列処理する**

---

## STEP 2 の構成

```text
on: push (branches: [main])
         │
         ▼
┌────────────────────────────────────────────┐
│ Job1: list_dirs                            │
│  - dirs を JSON 配列で $GITHUB_OUTPUT へ    │
└──────────────┬─────────────────────────────┘
               │ needs + outputs (matrix 展開)
       ┌───────┼───────┐
       ▼       ▼       ▼
┌──────────┐ ┌──────────┐ ┌──────────┐
│ process  │ │ process  │ │ process  │
│ src/app1 │ │ src/app2 │ │ src/app3 │
│ ls -la   │ │ ls -la   │ │ ls -la   │
└──────────┘ └──────────┘ └──────────┘
     fail-fast: false（並列・独立実行）
```

---

## FIXME 一覧

課題ファイル：`03-github-actions/handson/handson2/directory-checker-step2.yml`

| #      | 場所                          | 内容                                                       |
| ------ | ----------------------------- | ---------------------------------------------------------- |
| FIXME① | `get_dirs` ステップの `run:`  | ディレクトリ一覧を JSON 配列で `$GITHUB_OUTPUT` に出力する |
| FIXME② | `process` job の `matrix:`    | `fromJson()` を使って `dirs` を matrix に展開する          |
| FIXME③ | `process` job の `fail-fast:` | 1件失敗しても他の matrix を継続させる設定にする            |

---

## 動作確認

1. STEP 1 で使ったワークフローファイルを step2 の内容で上書きする

   ```bash
   cp 03-github-actions/handson/handson2/directory-checker-step2.yml .github/workflows/directory-checker.yml
   ```

2. 上書きしたファイルの FIXME を全て埋める

3. コミットして `main` に push する

   ```bash
   git add .github/workflows/directory-checker.yml
   git commit -m "STEP2: add dynamic matrix and fail-fast"
   git push origin main
   ```

4. **GitHub Actions タブ**で `list_dirs` → `process (src/app1)` / `process (src/app2)` / `process (src/app3)` の 3 job が並列で実行されることを確認する

5. 試しに `03-github-actions/src/app1` ディレクトリを一時的に削除してみて、その job だけが失敗し他は継続することを確認する

   ```bash
   # 削除
   rm -rf 03-github-actions/src/app1
   # 確認後に復元
   git restore 03-github-actions/src/app1/
   ```

確認できたら [STEP 3](step3.md) に進む。

---

## ヒント

### FIXME① — JSON 配列を `$GITHUB_OUTPUT` に書き込む

- JSON 配列は文字列として書き込む（シングルクォートで囲むと安全）
- `dirs` のキーで app1〜app3 の 3 ディレクトリを JSON 配列として出力する

### FIXME② — `fromJson()` で matrix を展開する

- `fromJson()` は JSON 文字列を配列に変換する GitHub Actions の組み込み関数
- `matrix:` の値には `${{ fromJson(...) }}` 形式で展開できる

### FIXME③ — `fail-fast` の設定

- `fail-fast: false` にすると、ある matrix が失敗しても他の matrix は継続して実行される
- デフォルトは `fail-fast: true`（1件失敗で残りを全キャンセル）
