#!/usr/bin/env bash
# ============================================================
# verify_domain_source_isolation.sh
# Sub-AC 10-2: Domain 모듈의 모든 .swift 소스 파일에
# `import Data` 또는 `import Networking` 구문이 없음을
# grep 기반으로 검증한다.
#
# Sub-AC 10-1(verify_domain_isolation.sh)이 Package.swift의
# 의존성 선언을 검사한다면, 이 스크립트는 실제 Swift 소스
# 파일(.swift) 내부의 import 구문을 직접 스캔한다.
#
# 검증 기준:
#   Packages/Domain/Sources/ 하위 모든 .swift 파일에
#   `import Data` 또는 `import Networking` 구문이 없어야 한다.
#
# 반환값:
#   exit 0 — 매칭 0건 (Clean Architecture 소스 격리 유지)
#   exit 1 — 매칭 1건 이상 (소스 레벨 격리 위반)
# ============================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
DOMAIN_SOURCES="${PROJECT_ROOT}/Packages/Domain/Sources"

# ── 디렉터리 존재 여부 확인 ──────────────────────────────────
if [[ ! -d "${DOMAIN_SOURCES}" ]]; then
  echo "❌ [FAIL] Domain/Sources 디렉터리를 찾을 수 없습니다: ${DOMAIN_SOURCES}"
  exit 1
fi

echo "============================================================"
echo " Sub-AC 10-2: Domain 소스 파일 import 격리 검증"
echo "============================================================"
echo ""
echo "🔍 검색 대상 디렉터리: ${DOMAIN_SOURCES}"
echo ""

# ── 대상 파일 목록 출력 ───────────────────────────────────────
SWIFT_FILES=()
while IFS= read -r -d '' file; do
  SWIFT_FILES+=("$file")
done < <(find "${DOMAIN_SOURCES}" -name "*.swift" -print0 | sort -z)

if [[ ${#SWIFT_FILES[@]} -eq 0 ]]; then
  echo "⚠️  [WARN] Domain/Sources 디렉터리에 .swift 파일이 없습니다."
  exit 1
fi

echo "📂 검사 대상 파일 (${#SWIFT_FILES[@]}개):"
for f in "${SWIFT_FILES[@]}"; do
  echo "   • $(basename "$f")  [${f#"${PROJECT_ROOT}/"}]"
done
echo ""

# ── grep 기반 금지 import 탐색 ───────────────────────────────
# 정확한 import 구문만 매칭 (주석, 문자열 리터럴 제외 불가하므로
# 라인 단위로 `import Data` 또는 `import Networking` 패턴 검색)
MATCH_COUNT=0
VIOLATIONS=""

for swift_file in "${SWIFT_FILES[@]}"; do
  rel_path="${swift_file#"${PROJECT_ROOT}/"}"

  # import Data 검색 (단어 경계: import 뒤에 정확히 "Data" 만)
  while IFS= read -r match_line; do
    MATCH_COUNT=$((MATCH_COUNT + 1))
    VIOLATIONS+="❌  ${rel_path}: ${match_line}\n"
  done < <(grep -nE "^[[:space:]]*import[[:space:]]+Data[[:space:]]*$" "${swift_file}" 2>/dev/null || true)

  # import Networking 검색
  while IFS= read -r match_line; do
    MATCH_COUNT=$((MATCH_COUNT + 1))
    VIOLATIONS+="❌  ${rel_path}: ${match_line}\n"
  done < <(grep -nE "^[[:space:]]*import[[:space:]]+Networking[[:space:]]*$" "${swift_file}" 2>/dev/null || true)
done

echo "------------------------------------------------------------"
echo " grep 결과"
echo "------------------------------------------------------------"

if [[ "${MATCH_COUNT}" -gt 0 ]]; then
  echo ""
  echo "❌ [FAIL] 금지된 import 구문 발견: ${MATCH_COUNT}건"
  echo ""
  echo -e "${VIOLATIONS}"
  echo ""
  echo "  Clean Architecture 원칙 위반:"
  echo "  Domain 레이어 소스 파일은 Data 또는 Networking 모듈을"
  echo "  직접 import 해서는 안 됩니다."
  echo "  의존성 역전 원칙(DIP)에 따라 Domain은 프로토콜만 정의하고,"
  echo "  구체적 구현은 Data 레이어에 위임해야 합니다."
  echo ""
  exit 1
else
  echo ""
  echo "✅ [PASS] 매칭 결과: 0건"
  echo ""
  echo "  Domain/Sources 하위 ${#SWIFT_FILES[@]}개 .swift 파일 전체 검사 완료"
  echo "  'import Data' 구문: 0건"
  echo "  'import Networking' 구문: 0건"
  echo ""
  echo "  Clean Architecture 소스 격리 원칙이 유지되고 있습니다. ✓"
  echo "  Domain 레이어는 Data/Networking 모듈에 소스 레벨 의존성이 없습니다."
  echo ""
  exit 0
fi
