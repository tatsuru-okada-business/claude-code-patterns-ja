#!/bin/bash
# lint-guard.sh — PreToolUse(Write|Edit) フック
# 書き込み先がロックファイルやビルド成果物でないかチェックする
# exit 0 → 許可, exit 2 → ブロック

INPUT=$(cat)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // empty' 2>/dev/null)

[ -z "$FILE_PATH" ] && exit 0

BASENAME=$(basename "$FILE_PATH")

# 自動生成ファイルへの書き込みをブロック
case "$BASENAME" in
  package-lock.json|yarn.lock|pnpm-lock.yaml|bun.lock|bun.lockb|Gemfile.lock|poetry.lock|Cargo.lock)
    echo "[Harness] ロックファイル ${BASENAME} への直接編集は推奨されません。パッケージマネージャ経由で更新してください。" >&2
    exit 2
    ;;
  *.min.js|*.min.css|*.bundle.js|*.chunk.js)
    echo "[Harness] ビルド成果物 ${BASENAME} への直接編集はできません。ソースファイルを編集してください。" >&2
    exit 2
    ;;
esac

# dist/, build/, node_modules/ への書き込みをブロック
case "$FILE_PATH" in
  */dist/*|*/build/*|*/node_modules/*|*/.next/*|*/target/*|*/__pycache__/*)
    echo "[Harness] ビルド出力ディレクトリへの直接編集はできません。ソースファイルを編集してください。" >&2
    exit 2
    ;;
esac

exit 0
