---
name: init-harness
description: "プロジェクトを分析してCLAUDE.md + .claude/rules/ を自動生成する。Claude Codeの品質パターンをプロジェクトに一括適用。"
argument-hint: "[--global でユーザーレベル~/.claude/rules/にも適用]"
allowed-tools: ["Read", "Glob", "Grep", "Bash", "Write", "Edit", "AskUserQuestion"]
---

# Init Harness — CLAUDE.md + Rules 自動生成

プロジェクトを分析し、3つの設定を自動生成する:
1. **CLAUDE.md** — プロジェクト固有の情報（言語、フレームワーク、ディレクトリ構成）
2. **`.claude/rules/`** — 品質ルール（否定的指示、可逆性レンズ、コードスタイル）
3. **`~/.claude/rules/`**（--global時） — 全プロジェクト共通の品質ルール

## Step 1: プロジェクト自動検出

以下を並列で検出:
- 言語（ファイル拡張子の比率）
- フレームワーク（package.json, pyproject.toml, Cargo.toml, go.mod）
- パッケージマネージャ（pnpm-lock.yaml → pnpm, yarn.lock → yarn 等）
- テストフレームワーク（vitest, jest, pytest, cargo test）
- リンター/フォーマッター（biome, eslint, prettier, ruff）
- ディレクトリ構造

## Step 2: CLAUDE.md生成

プロジェクトルートに `CLAUDE.md` を生成。既存があればマージ（上書きしない）。
CLAUDE.mdにはプロジェクト固有情報のみ。品質ルールはrulesディレクトリに分離。

```markdown
# CLAUDE.md

## プロジェクト情報
- 言語: [検出結果]
- フレームワーク: [検出結果]
- パッケージマネージャ: [検出結果]
- テスト: [検出結果]（実行: [コマンド]）
- リンター: [検出結果]

## ディレクトリ構造
[検出結果]

## プロジェクト固有の注意事項
[既存CLAUDEの内容 or 空欄]
```

200行以下を厳守。超える場合は`.claude/rules/`に分割。

## Step 3: .claude/rules/ 生成

`mkdir -p .claude/rules` で作成。以下のルールファイルを生成:

### .claude/rules/quality.md（全ファイル対象、常時適用）
```markdown
# コード品質ルール

- 結論を先に述べ、根拠を後に。「場合によります」で逃げず条件を明示して断定する
- 不確実な場合は「未確認:」プレフィックスを付けて断定する
- 頼まれていない機能追加、リファクタ、改善をしない
- 変更していないコードにコメント/docstring/型注釈を追加しない
- 1回しか使わないヘルパー関数を作らない。3行の重複は早すぎる抽象化より良い
- 起こり得ないシナリオのエラーハンドリングを追加しない
- 仮想的な将来要件のために設計しない
```

### .claude/rules/safety.md（全ファイル対象、常時適用）
```markdown
# 変更の安全性ルール

- ファイル編集・テスト実行・ローカル操作 → 自由に実行
- ファイル削除・git push・PR作成・外部サービス投稿 → 必ず確認してから実行
- --no-verify、force-push、main/masterへの直接push → 禁止
- .env、credentials、シークレットをコミットしない
- ロックファイル（package-lock.json等）を直接編集しない
```

### .claude/rules/testing.md（テストファイル対象、パス固有）
```yaml
---
paths:
  - "**/*.test.*"
  - "**/*.spec.*"
  - "**/tests/**"
  - "**/__tests__/**"
---
```
```markdown
# テストルール

- テストは実際の動作を検証する。実装の詳細をテストしない
- テスト名は「何が」「どうなるべきか」を日本語または英語で明確に書く
- モックは最小限に。外部依存のみモックする
- 1テストにつき1アサーション原則（複雑なケースは例外）
```

### .claude/rules/api.md（APIファイル対象、パス固有。検出時のみ生成）
```yaml
---
paths:
  - "src/api/**"
  - "src/routes/**"
  - "app/api/**"
---
```
```markdown
# APIルール

- 入力は必ずバリデーションする（Zodスキーマ等）
- エラーレスポンスは構造化する（status, message, code）
- 認証チェックを忘れない
- SQLインジェクション、XSS、コマンドインジェクションに注意
```

## Step 4: --global の場合（ユーザーレベルルール）

`~/.claude/rules/` にも品質ルールを配置。全プロジェクトで共通適用される。

```bash
mkdir -p ~/.claude/rules
```

`~/.claude/rules/quality.md` と `~/.claude/rules/safety.md` を生成。
プロジェクトルールはユーザールールより優先されるため、プロジェクト固有の上書きが可能。

## Step 5: 確認

AskUserQuestionで確認:
> 以下を設定します:
> - CLAUDE.md（プロジェクト情報）
> - .claude/rules/quality.md（品質ルール）
> - .claude/rules/safety.md（安全性ルール）
> - .claude/rules/testing.md（テストルール、パス固有）
> - .claude/rules/api.md（APIルール、パス固有）※API検出時のみ
> [--globalの場合] ~/.claude/rules/ にもコピー
>
> 進めてよいですか？

## Step 6: 結果表示

```
✓ CLAUDE.md を作成/更新しました
✓ .claude/rules/ に N 件のルールファイルを作成しました
  - quality.md（品質: 常時適用）
  - safety.md（安全性: 常時適用）
  - testing.md（テスト: テストファイルのみ）
  - api.md（API: APIファイルのみ）

これらのルールは次回セッションから自動的に適用されます。
/memory で読み込まれているか確認できます。
```
