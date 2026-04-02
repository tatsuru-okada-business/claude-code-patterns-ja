---
name: plugin-dev
description: "Claude Codeプラグインの新規作成を支援する。plugin.json/SKILL.md/hooks.jsonの仕様に基づいてスキャフォールドを生成する。"
when_to_use: "「プラグイン作って」「スキル作って」「フック作って」「plugin」「SKILL.md」「hooks.json」「plugin.json」と言われた時。"
user-invocable: true
argument-hint: "[プラグインの説明]"
allowed-tools: ["Read", "Write", "Edit", "Glob", "Grep", "Bash(mkdir:*)", "Bash(chmod:*)", "AskUserQuestion"]
---

# Plugin Dev — Claude Codeプラグイン開発支援

## Step 1: 要件ヒアリング

AskUserQuestionで以下を確認:
- プラグイン名
- 何をするプラグインか
- 必要なコンポーネント（スキル/コマンド/エージェント/フック/MCPサーバー）
- 配置場所

## Step 2: スキャフォールド生成

### 最小構成:
```
{name}/
├── .claude-plugin/plugin.json
└── skills/{skill-name}/SKILL.md
```

### フック付き:
```
{name}/
├── .claude-plugin/plugin.json
├── hooks/
│   └── {hook-name}.sh
└── skills/{skill-name}/SKILL.md
```

### フル構成:
```
{name}/
├── .claude-plugin/plugin.json
├── commands/{cmd}.md
├── skills/{skill}/SKILL.md
├── agents/{agent}.md
├── hooks/{hook}.sh
└── .mcp.json
```

## Step 3: ファイル生成

### plugin.json テンプレート
```json
{
  "name": "{name}",
  "version": "1.0.0",
  "description": "{description}",
  "author": { "name": "{author}" },
  "license": "MIT"
}
```

フックがある場合は `"hooks"` フィールドも追加。
MCPサーバーがある場合は `"mcpServers"` も追加。
ユーザー設定が必要なら `"userConfig"` も追加（sensitive: trueでKeychain保存）。

### SKILL.md テンプレート
```yaml
---
name: {skill-name}
description: "{description}"
when_to_use: "{trigger条件}"
user-invocable: true
allowed-tools: [{tools}]
---
```

### hooks.json / *.sh テンプレート
フックスクリプトは:
- `cat` でstdinからJSONを読む
- `jq` でフィールドを抽出
- stderr にメッセージを出力（Claudeに見える）
- exit 0（通過）/ exit 2（ブロック+追加ターン）

### 利用可能フックイベント（主要）
- **UserPromptSubmit** — ユーザー入力時（プロンプト強化に最適）
- **Stop** — 応答完了時（品質チェックに最適）
- **PreToolUse** — ツール実行前（ガードレールに最適）
- **PostToolUse** — ツール実行後（後処理に最適）
- **SessionStart** — セッション開始時（初期化に最適）
- **PreCompact** — 圧縮前（コンテキスト保存に最適）

## Step 4: テスト

```bash
claude --plugin-dir ./{name}
/reload-plugins
```
