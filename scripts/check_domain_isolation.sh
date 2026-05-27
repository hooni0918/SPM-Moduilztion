#!/usr/bin/env bash
#
# check_domain_isolation.sh
#
# Clean Architecture 제약: Domain 모듈은 Data 또는 Networking 을 import 하지 않는다.
# 본 스크립트는 위 제약을 검증하는 명령형 인터페이스(stable observable output)이다.
#
# 사용법:
#   scripts/check_domain_isolation.sh [<domain_sources_root>]
#
# 동작:
#   - <domain_sources_root> 기본값: Packages/Domain/Sources
#   - 디렉터리가 존재하지 않으면 'NO_DOMAIN_SOURCES' verdict 와 함께 종료코드 2.
#     (sibling AC 가 Domain 모듈을 만들기 전 단계에서 호출되어도 안정적인 출력을 유지.)
#   - 디렉터리가 존재하면 모든 .swift 파일에서 'import Data' / 'import Networking'
#     라인을 검사. 위반 0건이면 'DOMAIN_ISOLATION_OK' verdict + exit 0,
#     위반 발견 시 위반 라인 목록 + 'FORBIDDEN_IMPORT_FOUND' verdict + exit 1.
#
# 출력 포맷(stable):
#   DomainIsolationCheck root=<path>
#   scanned_files=<n>
#   violation_count=<n>
#   [VIOLATION <file>:<line> import <Module> :: <line text>]*
#   VERDICT: <DOMAIN_ISOLATION_OK|FORBIDDEN_IMPORT_FOUND|NO_DOMAIN_SOURCES>
#
# 호환성: macOS 기본 bash 3.2 + Linux bash 4+ 모두에서 동작하도록 mapfile/연관배열을 피한다.

set -u
set -o pipefail

ROOT="${1:-Packages/Domain/Sources}"

if [ ! -d "$ROOT" ]; then
    echo "DomainIsolationCheck root=$ROOT"
    echo "scanned_files=0"
    echo "violation_count=0"
    echo "VERDICT: NO_DOMAIN_SOURCES"
    exit 2
fi

# .swift 파일을 NUL 구분으로 수집해 공백/유니코드 파일명 안전 처리.
SWIFT_FILES_TMP="$(mktemp -t domain_isolation_files.XXXXXX)"
trap 'rm -f "$SWIFT_FILES_TMP" "$VIOLATIONS_TMP"' EXIT
VIOLATIONS_TMP="$(mktemp -t domain_isolation_violations.XXXXXX)"

find "$ROOT" -type f -name '*.swift' -print0 >"$SWIFT_FILES_TMP"

scanned=0
violation_count=0

# read -d '' 로 NUL 구분 읽기 (bash 3.2 지원)
while IFS= read -r -d '' f; do
    scanned=$((scanned + 1))
    # awk 로 라인 번호와 본문을 함께 추출
    awk '
        /^[[:space:]]*(@_exported[[:space:]]+)?import[[:space:]]+(Data|Networking)([[:space:]]|\.|$)/ {
            line = $0
            # trim leading/trailing whitespace
            sub(/^[[:space:]]+/, "", line)
            sub(/[[:space:]]+$/, "", line)
            mod = "Data"
            if (line ~ /(^|[[:space:]])import[[:space:]]+Networking([[:space:]]|\.|$)/) mod = "Networking"
            if (line ~ /(^|[[:space:]])import[[:space:]]+Data([[:space:]]|\.|$)/) mod = "Data"
            printf("VIOLATION %s:%d import %s :: %s\n", FILENAME, NR, mod, line)
        }
    ' "$f" >>"$VIOLATIONS_TMP"
done <"$SWIFT_FILES_TMP"

if [ -s "$VIOLATIONS_TMP" ]; then
    violation_count=$(wc -l <"$VIOLATIONS_TMP" | tr -d ' ')
fi

echo "DomainIsolationCheck root=$ROOT"
echo "scanned_files=$scanned"
echo "violation_count=$violation_count"
if [ "$violation_count" -gt 0 ]; then
    cat "$VIOLATIONS_TMP"
    echo "VERDICT: FORBIDDEN_IMPORT_FOUND"
    exit 1
else
    echo "VERDICT: DOMAIN_ISOLATION_OK"
    exit 0
fi
