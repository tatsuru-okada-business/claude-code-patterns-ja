#!/bin/bash
# agent-guard.sh — PreToolUse フック (matcher: Agent)
# サブエージェント起動前にClaude Codeのマルチエージェントパターンを適用
#
# exit 0 → 許可
# exit 2 → Claudeに再考を促す

INPUT=$(cat)
TOOL_INPUT=$(echo "$INPUT" | jq -r '.tool_input // empty' 2>/dev/null)

[ -z "$TOOL_INPUT" ] && exit 0

# エージェントのプロンプトを取得
PROMPT=$(echo "$TOOL_INPUT" | jq -r '.prompt // empty' 2>/dev/null)

[ -z "$PROMPT" ] && exit 0

PROMPT_LEN=${#PROMPT}

# パターン: プロンプトが短すぎる（100文字未満）→ コンテキスト不足の可能性
if [ "$PROMPT_LEN" -lt 100 ]; then
  echo "[Harness Agent] エージェントのプロンプトが短すぎます（${PROMPT_LEN}文字）。Claude Codeパターン: ワーカーは親のコンテキストを暗黙的に受け取れない。目的・対象ファイル・成功基準・コーディング規約を含めてください。" >&2
  exit 2
fi

exit 0
