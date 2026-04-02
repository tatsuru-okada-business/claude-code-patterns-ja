# claude-code-patterns-ja

Claude Code内部設計から抽出した開発強化ハーネス（日本語版）

> English version: [`claude-code-patterns/`](../claude-code-patterns/)

## 概要

Claude Codeが内部で使用している開発パターンを、どのプロジェクトでも再現できるようにプラグイン化したものです。カスタムエージェント、フック、スキル、コマンド、ルールテンプレートの5つのコンポーネントで構成されます。

## インストール

```bash
# 1. マーケットプレイスを追加
/plugin marketplace add Plusing-net/plusing-claude-skills

# 2. プラグインをインストール
/plugin install claude-code-patterns-ja@plusing-marketplace
```

> **Note**: プライベートリポジトリの場合、事前に `export GITHUB_TOKEN=$(gh auth token)` が必要です。

### ローカルテスト（開発用）

```bash
claude --plugin-dir /path/to/claude-code-patterns-ja
```

## クイックスタート

```bash
# 1. プロジェクトを初期化（CLAUDE.md + ルール自動生成）
/claude-code-patterns-ja:init-harness

# 2. プロジェクトの健康状態を確認
/claude-code-patterns-ja:health-check

# 3. スキルを使って開発
/claude-code-patterns-ja:dev-flow 認証機能を実装して
/claude-code-patterns-ja:design-first APIのリファクタリング
/claude-code-patterns-ja:deep-think マイクロサービスとモノリスの選択
/claude-code-patterns-ja:parallel-attack テストを一括修正
```

## コンポーネント一覧

### エージェント（agents/）

専門的な役割を持つ4つのエージェント。

| エージェント | 説明 | モデル |
|-------------|------|--------|
| `architect` | 設計・アーキテクチャ分析 | opus |
| `code-reviewer` | コード品質レビュー | sonnet |
| `debugger` | エラー・バグのデバッグ | inherit |
| `security-auditor` | OWASP Top 10セキュリティ監査 | sonnet |

### フック（hooks/）

ファイル編集やエージェント起動時に自動実行される5つのスクリプト。

| フック | タイミング | 説明 |
|--------|----------|------|
| `agent-guard.sh` | PreToolUse(Agent) | サブエージェントのプロンプト品質チェック |
| `lint-guard.sh` | PreToolUse(Write/Edit) | ロックファイル・ビルド成果物への書き込み防止 |
| `auto-format.sh` | PostToolUse(Write/Edit) | biome/prettier/ruff による自動整形 |
| `typecheck.sh` | PostToolUse(Write/Edit) | tsc/pyright による型チェック |
| `auto-test.sh` | PostToolUse(Write/Edit) | 関連テストの自動検出・実行 |

### スキル（skills/）

開発ワークフローを体系化した5つのスキル。

| スキル | コマンド | 説明 |
|--------|---------|------|
| `deep-think` | `/deep-think` | 構造化推論で複雑な問題を分析 |
| `design-first` | `/design-first` | 実装前の設計確定（Plan Mode） |
| `dev-flow` | `/dev-flow` | 設計→実装→テスト→レビューの全フロー |
| `parallel-attack` | `/parallel-attack` | マルチエージェント並列実行 |
| `plugin-dev` | `/plugin-dev` | プラグインのスキャフォールド生成 |

### コマンド（commands/）

プロジェクト管理用の3つのコマンド。

| コマンド | 説明 |
|---------|------|
| `/init-harness` | CLAUDE.md + .claude/rules/ の自動生成 |
| `/health-check` | プロジェクトの健康状態を診断 |
| `/run-hooks-test` | フックの動作テスト |

### テンプレート（templates/）

CLAUDE.md テンプレートと、`.claude/rules/` に配置するルールファイル群。

| ファイル | 説明 |
|---------|------|
| `CLAUDE.md.template` | プロジェクト情報の雛形 |
| `rules/quality.md` | コード品質ルール |
| `rules/safety.md` | 変更の安全性ルール |
| `rules/testing.md` | テストルール（パス固有） |
| `rules/api.md` | APIルール（パス固有） |

## アーキテクチャ

```
claude-code-patterns-ja/
├── .claude-plugin/
│   └── plugin.json          ... プラグイン定義
├── agents/                  ... 専門エージェント
│   ├── architect.md              設計分析
│   ├── code-reviewer.md          コードレビュー
│   ├── debugger.md               デバッグ
│   └── security-auditor.md       セキュリティ監査
├── hooks/                   ... 自動実行フック
│   ├── hooks.json                フック設定
│   ├── agent-guard.sh            エージェントガード
│   ├── lint-guard.sh             書き込みガード
│   ├── auto-format.sh            自動整形
│   ├── typecheck.sh              型チェック
│   └── auto-test.sh              自動テスト
├── skills/                  ... 開発スキル
│   ├── deep-think/               構造化推論
│   ├── design-first/             設計先行
│   ├── dev-flow/                 全開発フロー
│   ├── parallel-attack/          並列実行
│   └── plugin-dev/               プラグイン開発
├── commands/                ... 管理コマンド
│   ├── init-harness.md           初期化
│   ├── health-check.md           診断
│   └── run-hooks-test.md         テスト
└── templates/               ... テンプレート・ルール
    ├── CLAUDE.md.template        CLAUDE.md雛形
    └── rules/
        ├── quality.md            品質ルール
        ├── safety.md             安全性ルール
        ├── testing.md            テストルール
        └── api.md                APIルール
```

### フック実行フロー

```
ユーザーがコードを編集
        │
        ▼
  ┌─────────────┐
  │ PreToolUse  │
  │ (Write/Edit)│
  └──────┬──────┘
         │
    lint-guard.sh ── ロックファイル? ──→ ブロック (exit 2)
         │
         ▼ (通過)
    ファイル書き込み実行
         │
  ┌──────┴──────┐
  │ PostToolUse │
  │ (Write/Edit)│
  └──────┬──────┘
         │
         ├── auto-format.sh  ─── 自動整形（同期）
         │
         ├── typecheck.sh    ─── 型チェック（非同期）
         │
         └── auto-test.sh   ─── テスト実行（非同期）
```

## ライセンス

## English Version

English version: [claude-code-patterns](https://github.com/tatsuru-okada-business/claude-code-patterns)

## Author

**Tatsuru Okada** — CEO at [Plusing Inc.](https://plusing.inc/)（AI技術企業）

## License

MIT
