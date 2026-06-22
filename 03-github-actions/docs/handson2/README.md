# ハンズオン② 概要
## 積み上げ形式：outputs → matrix → artifact

---

## 概要

1 つのワークフロー（`03-github-actions/handson/handson2/directory-checker.yml`）を STEP ごとに段階的に拡張していく。

| STEP       | 時間 | 追加する要素                                                | 課題ファイル             |
| ---------- | ---- | ----------------------------------------------------------- | ------------------------ |
| **STEP 1** | 15分 | `uses` / `$GITHUB_OUTPUT` / `outputs` / `working-directory` | `docs/handson2/step1.md` |
| **STEP 2** | 20分 | 動的 `matrix` / `fromJson()` / `fail-fast`                  | `docs/handson2/step2.md` |
| **STEP 3** | 20分 | `permissions` / `artifact` / `if: success() \|\| failure()` | `docs/handson2/step3.md` |

---

## 完成形のイメージ

```text
on: push (branches: [main])
         │
         ▼
┌────────────────────────────────────────────────────────┐
│ Job1: list_dirs                                        │
│  $GITHUB_OUTPUT でディレクトリ一覧を JSON 出力         │
└──────────────────────────┬─────────────────────────────┘
                           │ needs + outputs (dirs)
                           ▼
┌────────────────────────────────────────────────────────┐
│ Job2: process                                          │
│  matrix: ["03-github-actions/src/app1",                │
│           "03-github-actions/src/app2",                │
│           "03-github-actions/src/app3"]                │
│  各ディレクトリを working-directory で並列処理         │
│  → 結果を artifact として保存                          │
└────────────────────────────────────────────────────────┘
```

---

## 取り組み方

各 STEP の課題ファイル（`docs/handson2/step1.md` 〜 `step3.md`）に従って、
`03-github-actions/handson/handson2/directory-checker.yml` を修正してください。

各 STEP 完了後に `.github/workflows/directory-checker.yml` にコピーして push し、
Actions タブで動作を確認してから次の STEP に進みます。
