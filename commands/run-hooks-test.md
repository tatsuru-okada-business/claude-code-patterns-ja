---
name: run-hooks-test
description: "フックの動作テスト。各フックスクリプトを手動実行して正常に動くか確認する。"
disable-model-invocation: true
allowed-tools: ["Bash", "Read"]
---

# Hooks Test — フック動作確認

## Step 0: CLAUDE_PLUGIN_ROOT を確認

まず、プラグインルートのパスを確認してください:
```bash
echo "CLAUDE_PLUGIN_ROOT=${CLAUDE_PLUGIN_ROOT:-not set}"
ls "${CLAUDE_PLUGIN_ROOT}/hooks/" 2>/dev/null || echo "CLAUDE_PLUGIN_ROOT が未設定またはパスが無効です"
```

もし未設定なら、以下の絶対パスで直接テストします:
```bash
PLUGIN_DIR="/Users/to/Documents/productCodes/plusing-claude-skills/plugins/claude-code-patterns"
ls "$PLUGIN_DIR/hooks/"
```

以降、`$PLUGIN_DIR` をこの絶対パスとして使います。

## Step 1: project-health.sh（SessionStart相当）
```bash
PLUGIN_DIR="/Users/to/Documents/productCodes/plusing-claude-skills/plugins/claude-code-patterns"
echo '{"cwd":"'$(pwd)'"}' | "$PLUGIN_DIR/hooks/project-health.sh" 2>&1; echo "Exit: $?"
```

## Step 2: lint-guard.sh（ブロックテスト）
```bash
PLUGIN_DIR="/Users/to/Documents/productCodes/plusing-claude-skills/plugins/claude-code-patterns"
echo '{"tool_input":{"file_path":"package-lock.json"}}' | "$PLUGIN_DIR/hooks/lint-guard.sh" 2>&1; echo "Exit: $?"
```

## Step 3: lint-guard.sh（通過テスト）
```bash
PLUGIN_DIR="/Users/to/Documents/productCodes/plusing-claude-skills/plugins/claude-code-patterns"
echo '{"tool_input":{"file_path":"src/index.ts"}}' | "$PLUGIN_DIR/hooks/lint-guard.sh" 2>&1; echo "Exit: $?"
```

## Step 4: agent-guard.sh（ブロックテスト）
```bash
PLUGIN_DIR="/Users/to/Documents/productCodes/plusing-claude-skills/plugins/claude-code-patterns"
echo '{"tool_input":{"prompt":"hello"}}' | "$PLUGIN_DIR/hooks/agent-guard.sh" 2>&1; echo "Exit: $?"
```

## Step 5: agent-guard.sh（通過テスト）
```bash
PLUGIN_DIR="/Users/to/Documents/productCodes/plusing-claude-skills/plugins/claude-code-patterns"
echo '{"tool_input":{"prompt":"Please analyze the authentication module in src/auth/ and report any security vulnerabilities. Check for SQL injection, XSS, and authentication bypass issues."}}' | "$PLUGIN_DIR/hooks/agent-guard.sh" 2>&1; echo "Exit: $?"
```

## レポート
各テストの結果を表にまとめてください:

| フック | テスト | 期待Exit | 実際Exit | 状態 |
|--------|--------|---------|---------|------|
