#!/usr/bin/env bash
# check-docs.sh
# docs/ 디렉터리에 step-XX.md 형식의 파일이 존재하는지 검증한다.
# 종료 코드: 0 = 통과, 1 = 실패

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
DOCS_DIR="$PROJECT_ROOT/docs"

echo "========================================"
echo "  docs/step-*.md 파일 존재 여부 검증"
echo "========================================"
echo ""

# 1. docs/ 디렉터리 존재 여부 확인
if [ ! -d "$DOCS_DIR" ]; then
    echo "❌ FAIL: docs/ 디렉터리가 존재하지 않습니다."
    echo "   경로: $DOCS_DIR"
    exit 1
fi
echo "✅ docs/ 디렉터리 확인: $DOCS_DIR"

# 2. step-*.md 파일 개수 확인
STEP_FILE_COUNT=$(ls "$DOCS_DIR"/step-*.md 2>/dev/null | wc -l | tr -d ' ')

echo ""
echo "📄 발견된 step-*.md 파일 목록:"
if ls "$DOCS_DIR"/step-*.md 2>/dev/null | head -20; then
    :
else
    echo "   (없음)"
fi
echo ""
echo "📊 총 파일 수: $STEP_FILE_COUNT"

# 3. Assert: 파일 수 >= 1
if [ "$STEP_FILE_COUNT" -ge 1 ]; then
    echo ""
    echo "✅ PASS: docs/step-*.md 파일이 ${STEP_FILE_COUNT}개 존재합니다."
    echo "   기준: 1개 이상 → 충족"
    exit 0
else
    echo ""
    echo "❌ FAIL: docs/step-*.md 파일이 없습니다."
    echo "   docs/ 디렉터리에 step-01.md 형식의 파일을 최소 1개 이상 생성하세요."
    exit 1
fi
