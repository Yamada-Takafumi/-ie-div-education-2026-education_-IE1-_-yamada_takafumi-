# STEP 1 — outputs・$GITHUB_OUTPUT・working-directory

**所要時間：15分**

---

## 目的

**`list_dirs` job が出力したディレクトリパスを、後続の `process` job に渡して使う**

---

## STEP 1 の構成

```text
on: push (branches: [main])
         │
         ▼
┌──────────────────────────────────────┐
│ Job1: list_dirs                      │
│  - uses: actions/checkout@v4         │
│  - $GITHUB_OUTPUT で dirs を出力       │
└──────────────────┬───────────────────┘
                   │ needs + outputs
                   ▼
┌──────────────────────────────────────┐
│ Job2: process                        │
│  - needs.list_dirs.outputs.dirs 参照 │
│  - working-directory で ls -la 実行  │
└──────────────────────────────────────┘
```

---

## FIXME 一覧

課題ファイル：`03-github-actions/handson/handson2/directory-checker-step1.yml`

| #      | 場所                                  | 内容                                                      |
| ------ | ------------------------------------- | --------------------------------------------------------- |
| FIXME① | `list_dirs` job の `outputs:`         | `get_dirs` ステップの出力を job の outputs として宣言する |
| FIXME② | `get_dirs` ステップの `run:`          | `dirs` の値を `$GITHUB_OUTPUT` に書き込む                 |
| FIXME③ | `process` job の `working-directory:` | `list_dirs` の `dirs` を参照する                          |

---

## 動作確認

1. `main` ブランチにいることを確認する

   ```bash
   git checkout main
   ```

2. `03-github-actions/handson/handson2/directory-checker-step1.yml` を `.github/workflows/directory-checker.yml` にコピーする

   ```bash
   cp 03-github-actions/handson/handson2/directory-checker-step1.yml .github/workflows/directory-checker.yml
   ```

3. コピーしたファイルの FIXME を全て埋める

4. コミットして `main` に push する

   ```bash
   git add .github/workflows/directory-checker.yml
   git commit -m "STEP1: add outputs and working-directory"
   git push origin main
   ```

5. **GitHub Actions タブ**で `list_dirs` → `process` の順に実行されることを確認する

6. `process` job のログで `ls -la` の出力に `03-github-actions/src/app1` の内容（`.gitkeep`・`STEP1.md`）が表示されることを確認する

確認できたら [STEP 2](step2.md) に進む。

---

## ヒント

### FIXME① — `outputs:` の宣言

- job の outputs は `outputs:` キーの下に `出力名: ${{ steps.<id>.outputs.<key> }}` の形式で宣言する
- ステップ ID `get_dirs` が出力するキー名は `dirs`

### FIXME② — `$GITHUB_OUTPUT` への書き込み

- ステップの出力は `echo "key=value" >> $GITHUB_OUTPUT` の形式で書き込む
- 今回設定する値は `src/app1`（ディレクトリのパス）

### FIXME③ — 後続 job からの outputs 参照

- 後続 job からは `${{ needs.<job名>.outputs.<key> }}` で参照できる
- 参照する job 名は `list_dirs`、キー名は `dirs`
- `working-directory` は `03-github-actions/${{ 参照式 }}` の形式で指定する