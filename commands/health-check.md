---
name: health-check
description: "プロジェクトの健康状態を診断する。SessionStartフックと同じチェックを手動実行。"
disable-model-invocation: true
allowed-tools: ["Bash", "Read", "Glob", "Grep"]
---

# Health Check — プロジェクト診断

以下を順番にチェックして結果を報告してください。

## 1. Git状態
```bash
git status --porcelain 2>/dev/null | wc -l
git branch --show-current 2>/dev/null
```
- 未コミット変更が20件以上 → 警告
- main/masterブランチで作業中 → 警告

## 2. CLAUDE.md
- プロジェクトルートに `CLAUDE.md` または `.claude/CLAUDE.md` があるか確認
- なければ → 「/init-harness で生成できます」と案内

## 3. .claude/rules/
- `.claude/rules/` ディレクトリが存在し、中にmdファイルがあるか確認
- なければ → 「/init-harness でルールを生成できます」と案内

## 4. テスト設定
- package.json に "test" スクリプトがあるか
- pyproject.toml / Cargo.toml / go.mod があるか
- テスト設定がなければ → 警告

## 5. リンター/フォーマッター
- biome.json / .eslintrc* / .prettierrc* / ruff.toml があるか
- なければ → 「フォーマッターの設定を推奨」と案内

## レポート形式
```
## プロジェクト診断結果

| 項目 | 状態 | 詳細 |
|------|------|------|
| Git | ✓/⚠ | ... |
| CLAUDE.md | ✓/⚠ | ... |
| .claude/rules/ | ✓/⚠ | ... |
| テスト | ✓/⚠ | ... |
| フォーマッター | ✓/⚠ | ... |
```
