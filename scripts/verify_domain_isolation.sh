#!/usr/bin/env bash
# ============================================================
# verify_domain_isolation.sh
# Sub-AC 10-1: Domain 모듈이 Data 및 Networking 모듈에
# 의존하지 않음을 검증하는 스크립트.
#
# 검증 기준:
#   Packages/Domain/Package.swift의 dependencies 배열에
#   "Data" 또는 "Networking" 타겟 참조가 존재하지 않아야 한다.
#
# 반환값:
#   exit 0 — 위반 없음 (Clean Architecture 격리 유지)
#   exit 1 — 위반 발견 (격리 깨짐)
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
DOMAIN_PACKAGE="${PROJECT_ROOT}/Packages/Domain/Package.swift"

# ── 파일 존재 여부 확인 ───────────────────────────────────────
if [[ ! -f "${DOMAIN_PACKAGE}" ]]; then
  echo "❌ [FAIL] Domain/Package.swift 파일을 찾을 수 없습니다: ${DOMAIN_PACKAGE}"
  exit 1
fi

echo "🔍 검증 대상: ${DOMAIN_PACKAGE}"
echo ""

# ── 금지 패턴 정의 ────────────────────────────────────────────
# package(path:) 참조 및 target dependency 참조 모두 탐지
FORBIDDEN_PATTERNS=(
  '"Data"'
  '\"Data\"'
  'path: "../Data"'
  'path: "../../Data"'
  '"Networking"'
  '\"Networking\"'
  'path: "../Networking"'
  'path: "../../Networking"'
  'name: "Data"'
  'name: "Networking"'
)

VIOLATIONS=0

for pattern in "${FORBIDDEN_PATTERNS[@]}"; do
  if grep -qF "${pattern}" "${DOMAIN_PACKAGE}" 2>/dev/null; then
    echo "❌ [위반] 금지된 의존성 발견: ${pattern}"
    grep -nF "${pattern}" "${DOMAIN_PACKAGE}" | sed 's/^/   Line /'
    VIOLATIONS=$((VIOLATIONS + 1))
  fi
done

echo ""

# ── 실제 dependencies 내용 출력 ───────────────────────────────
echo "📋 Domain/Package.swift 의존성 선언:"
# dependencies 블록을 추출해서 보여줌
awk '/dependencies: \[/,/\]/' "${DOMAIN_PACKAGE}" | head -20
echo ""

# ── 결과 보고 ─────────────────────────────────────────────────
if [[ "${VIOLATIONS}" -gt 0 ]]; then
  echo "❌ [FAIL] Domain 모듈 격리 위반: ${VIOLATIONS}개 위반 항목 발견"
  echo "   Clean Architecture 원칙: Domain 레이어는 Data/Networking에 의존할 수 없습니다."
  exit 1
else
  echo "✅ [PASS] Domain 모듈 격리 검증 완료"
  echo "   Data 및 Networking 타겟 참조 없음 — Clean Architecture 격리 유지됨"
  exit 0
fi
