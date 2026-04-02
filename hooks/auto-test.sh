#!/bin/bash
# auto-test.sh — PostToolUse(Write|Edit) フック
# ファイル変更後に関連テストを自動検出・実行する
# 改善: プロジェクト設定からテストランナーを検出、幅広いテストファイル配置に対応

INPUT=$(cat)
CWD=$(echo "$INPUT" | jq -r '.cwd // empty' 2>/dev/null)
FILE_PATH=$(echo "$INPUT" | jq -r '.tool_input.file_path // .tool_input.path // empty' 2>/dev/null)

[ -z "$CWD" ] || [ -z "$FILE_PATH" ] && exit 0
cd "$CWD" 2>/dev/null || exit 0

# テスト対象外の拡張子
case "$FILE_PATH" in
  *.md|*.json|*.yaml|*.yml|*.toml|*.css|*.scss|*.html|*.svg|*.png|*.jpg|*.lock|*.lockb)
    exit 0 ;;
esac

# テストファイル自体の変更はスキップ（無限ループ防止）
case "$FILE_PATH" in
  *.test.*|*.spec.*|*_test.*|*_spec.*|test_*|*/__tests__/*|*/tests/test_*)
    exit 0 ;;
esac

BASENAME=$(basename "$FILE_PATH" | sed 's/\.[^.]*$//')
DIR=$(dirname "$FILE_PATH")
EXT="${FILE_PATH##*.}"

# 関連テストファイルを幅広く探す
TEST_FILE=""
SEARCH_PATTERNS=(
  "${DIR}/${BASENAME}.test.${EXT}"
  "${DIR}/${BASENAME}.spec.${EXT}"
  "${DIR}/${BASENAME}_test.${EXT}"
  "${DIR}/__tests__/${BASENAME}.test.${EXT}"
  "${DIR}/__tests__/${BASENAME}.spec.${EXT}"
  "${DIR}/../__tests__/${BASENAME}.test.${EXT}"
  "${DIR}/../tests/${BASENAME}.test.${EXT}"
  "${DIR}/tests/test_${BASENAME}.py"
  "${DIR}/tests/${BASENAME}_test.py"
  "${DIR}/../tests/test_${BASENAME}.py"
  "tests/test_${BASENAME}.py"
  "test/${BASENAME}_test.go"
)

for pattern in "${SEARCH_PATTERNS[@]}"; do
  if [ -f "$pattern" ]; then
    TEST_FILE="$pattern"
    break
  fi
done

# パターンで見つからなければ find で探す（1秒タイムアウト）
if [ -z "$TEST_FILE" ]; then
  TEST_FILE=$(timeout 1 find . -maxdepth 5 \( \
    -name "${BASENAME}.test.*" -o \
    -name "${BASENAME}.spec.*" -o \
    -name "${BASENAME}_test.*" -o \
    -name "test_${BASENAME}.*" \
  \) -not -path "*/node_modules/*" -not -path "*/.git/*" -print -quit 2>/dev/null)
fi

[ -z "$TEST_FILE" ] && exit 0

# テストランナーを検出して実行
if [ -f "vitest.config.ts" ] || [ -f "vitest.config.js" ] || [ -f "vitest.config.mts" ]; then
  RESULT=$(npx vitest run "$TEST_FILE" --reporter=dot 2>&1 | tail -5)
elif [ -f "jest.config.ts" ] || [ -f "jest.config.js" ] || [ -f "jest.config.mjs" ]; then
  RESULT=$(npx jest "$TEST_FILE" --no-coverage 2>&1 | tail -5)
elif [ -f "pyproject.toml" ] && command -v pytest &>/dev/null; then
  RESULT=$(pytest "$TEST_FILE" -q --tb=line 2>&1 | tail -5)
elif [ -f "Cargo.toml" ]; then
  RESULT=$(cargo test --quiet 2>&1 | tail -5)
elif [ -f "go.mod" ]; then
  TEST_DIR=$(dirname "$TEST_FILE")
  RESULT=$(go test "./${TEST_DIR}/..." 2>&1 | tail -5)
else
  exit 0
fi

EXIT_CODE=$?
if [ $EXIT_CODE -ne 0 ]; then
  echo "[Harness テスト] ${TEST_FILE} が失敗:" >&2
  echo "$RESULT" >&2
  exit 2
fi

echo "[Harness テスト] ${TEST_FILE} — PASS" >&2
exit 0
