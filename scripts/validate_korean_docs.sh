#!/usr/bin/env bash
# validate_korean_docs.sh
#
# 설계 의도:
#   collect_step_files 와 korean_ratio 를 조합하여 docs/step-XX.md 파일 전체에
#   한국어(AC00–D7A3) 문자가 1개 이상 포함되어 있는지 검증한다.
#   - 모든 파일 통과 → exit 0
#   - 한 파일이라도 한국어 비율 == 0 → exit 1
#   - step 파일이 한 개도 없을 때도 → exit 1 (문서 누락으로 간주)
#
# 대안 및 트레이드오프:
#   순수 bash grep으로도 구현할 수 있지만, 이미 작성된 Python 유틸리티
#   (collect_step_files, korean_ratio)를 재사용함으로써 로직 중복을 막는다.
#
# 사용법:
#   bash scripts/validate_korean_docs.sh [PROJECT_ROOT]
#   PROJECT_ROOT 를 생략하면 스크립트가 위치한 폴더의 부모 디렉터리를 사용한다.

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="${1:-$(dirname "$SCRIPT_DIR")}"

# Python 인라인 코드에 SCRIPT_DIR / PROJECT_ROOT 를 sys.argv 로 전달한다.
# 헤어독 내부에서 셸 변수 치환을 방지하기 위해 'PYEOF' (싱글 쿼트) 사용.
python3 - "$SCRIPT_DIR" "$PROJECT_ROOT" <<'PYEOF'
import sys
from pathlib import Path

script_dir  = sys.argv[1]
project_root = sys.argv[2]

# scripts/ 경로를 sys.path 에 추가하여 같은 디렉터리의 모듈을 import 한다.
sys.path.insert(0, script_dir)

from collect_step_files import collect_step_files
from korean_ratio import korean_ratio

SEP = "=" * 52

print(SEP)
print("  docs/step-XX.md 한국어 포함 여부 검증")
print(SEP)
print(f"  프로젝트 루트: {project_root}")
print()

files = collect_step_files(project_root)

if not files:
    print("❌ FAIL: docs/ 에 step-XX.md 파일이 존재하지 않습니다.")
    print("   최소 1개 이상의 step-XX.md 파일이 필요합니다.")
    sys.exit(1)

failed_files = []

for filepath in files:
    content = filepath.read_text(encoding="utf-8")
    ratio = korean_ratio(content)
    mark = "✅" if ratio > 0 else "❌"
    print(f"  {mark}  {filepath.name}: 한국어 비율 = {ratio:.4f}")
    if ratio <= 0:
        failed_files.append(filepath.name)

print()

if failed_files:
    print(f"❌ FAIL: 다음 파일에 한국어 문자가 없습니다 → {failed_files}")
    print("   각 step-XX.md 파일에 최소 1개 이상의 한국어 문자를 포함해야 합니다.")
    sys.exit(1)

print(f"✅ PASS: {len(files)}개 step 파일 전체에 한국어가 포함되어 있습니다.")
sys.exit(0)
PYEOF
