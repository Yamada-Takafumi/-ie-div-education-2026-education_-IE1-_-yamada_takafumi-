# STEP 3 — artifact + permissions

**所要時間：15分**

---

## 目的

**各 job の実行結果をファイルに書き出し、artifact として保存する**

---

## STEP 3 の構成

```text
on: push (branches: [main])
permissions: ...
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
│ ls -la > │ │ ls -la > │ │ ls -la > │
│ result   │ │ result   │ │ result   │
│ upload-  │ │ upload-  │ │ upload-  │
│ artifact │ │ artifact │ │ artifact │
└──────────┘ └──────────┘ └──────────┘
```

---

## FIXME 一覧

課題ファイル：`03-github-actions/handson/handson2/directory-checker-step3.yml`

| #      | 場所                                   | 内容                                            |
| ------ | -------------------------------------- | ----------------------------------------------- |
| FIXME① | workflow ルートレベルの `permissions:` | ワークフローに必要な権限を設定する              |
| FIXME② | artifact 保存ステップの `uses:`        | artifact をアップロードするアクションを指定する |
| FIXME③ | artifact 保存ステップの `if:`          | 成否に関わらず必ず実行されるよう条件を設定する  |

---

## 動作確認

1. STEP 2 で使ったワークフローファイルを step3 の内容で上書きする

   ```bash
   cp 03-github-actions/handson/handson2/directory-checker-step3.yml .github/workflows/directory-checker.yml
   ```

2. 上書きしたファイルの FIXME を全て埋める

3. コミットして `main` に push する

   ```bash
   git add .github/workflows/directory-checker.yml
   git commit -m "STEP3: add artifact upload and permissions"
   git push origin main
   ```

4. **GitHub Actions タブ**で全 matrix job が完了したことを確認する

5. Actions 実行ページ下部の **Artifacts** セクションに `result-0` / `result-1` / `result-2` が表示されることを確認する

6. いずれかの artifact をダウンロードし、`result.txt` の中に `ls -la` の出力が含まれていることを確認する

> 表示されない場合は画面更新をして、再度確認してください。

おつかれさまでした！

---

## ヒント

### FIXME① — `permissions:` の設定場所

- `permissions:` は `on:` と同じ階層（workflow ルートレベル）に書く
- ここで設定した権限が全 job に適用される（job レベルで上書きも可能）
- 設定が必要なキーは `contents`（リポジトリ読み取り）

### FIXME② — `upload-artifact` アクション

- GitHub の公式アクション `actions/upload-artifact` を使用する
- バージョンは `v4` を指定する

### FIXME③ — 常に実行する `if:` 条件

- `success()` は step が成功した場合に `true`、`failure()` は失敗した場合に `true`
- `||` で OR 結合すると成否に関わらず実行できる
