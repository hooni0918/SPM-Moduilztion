#!/usr/bin/env python3
"""
check_keywords.py
docs 파일 집합에서 지정한 키워드가 모두 존재하는지 검증하는 유틸리티.

설계 의도:
  - 튜토리얼 문서(docs/step-XX.md), 루트 README, 모듈별 README 등이
    반드시 포함해야 하는 핵심 키워드를 일괄 검증하기 위해 사용한다.
  - 각 filePath 내용을 순차적으로 읽어 전체 파일 집합을 하나의 텍스트 공간으로
    합산(OR 논리)하여 키워드 누락 여부를 판단한다.
  - 파일을 읽지 못하는 경우(IOError 등)는 해당 파일을 빈 문자열로 간주한다.

대안 및 트레이드오프:
  ┌─────────────────────────────┬──────────────────────────┬────────────────────────────────┐
  │ 방법                         │ 장점                     │ 단점                           │
  ├─────────────────────────────┼──────────────────────────┼────────────────────────────────┤
  │ 파일별 AND 검증              │ 파일 단위 정밀 추적 가능  │ 동일 키워드의 파일 간 분산 허용 안 됨 │
  │ 전체 파일 OR 합산(채택)       │ 키워드 분산 배치 허용    │ 어느 파일에 있는지 추적 불가    │
  │ grep -r 셸 호출              │ 코드 최소화              │ 플랫폼 의존, 테스트 어려움      │
  └─────────────────────────────┴──────────────────────────┴────────────────────────────────┘
  → 파일 경로 목록을 인자로 받아 Python 내부에서 처리하는 방식을 채택한다.
    이로써 플랫폼 독립성을 유지하고 단위 테스트가 mock 입력으로 독립 실행 가능해진다.

사용법:
  함수로 직접 import:
    from check_keywords import check_keywords
    missing = check_keywords(["/path/to/README.md"], ["Clean Architecture", "SwiftUI"])

  CLI:
    python3 check_keywords.py <keyword1> <keyword2> ... -- <file1> <file2> ...
"""

from __future__ import annotations

from pathlib import Path


def check_keywords(file_paths: list[str], keywords: list[str]) -> list[str]:
    """
    파일 집합(file_paths) 전체에서 각 키워드가 하나라도 존재하는지 검사한다.

    모든 파일 내용을 합산한 뒤, 존재하지 않는 키워드 목록만 반환한다.

    Args:
        file_paths: 검사할 파일 경로 문자열 목록.
                    파일을 읽을 수 없으면 해당 파일은 빈 문자열로 간주한다.
        keywords:   파일 집합에 반드시 존재해야 하는 키워드 문자열 목록.

    Returns:
        누락된 키워드 목록. 모든 키워드가 발견되면 빈 리스트를 반환한다.

    Examples:
        >>> # happy: 모든 키워드 존재
        >>> check_keywords(["/path/README.md"], ["SwiftUI", "iOS"])
        []

        >>> # failure: 일부 키워드 누락
        >>> check_keywords(["/path/README.md"], ["SwiftUI", "Android"])
        ['Android']
    """
    # 파일 집합 전체의 텍스트를 하나로 합산한다.
    combined_text = ""
    for path_str in file_paths:
        try:
            combined_text += Path(path_str).read_text(encoding="utf-8")
        except (OSError, UnicodeDecodeError):
            # 파일 읽기 실패 시 해당 파일을 빈 문자열로 처리한다.
            combined_text += ""

    # 합산된 텍스트에서 누락된 키워드를 수집한다.
    missing: list[str] = [kw for kw in keywords if kw not in combined_text]
    return missing


# ---------------------------------------------------------------------------
# CLI 진입점
# ---------------------------------------------------------------------------

if __name__ == "__main__":
    import sys

    args = sys.argv[1:]
    if "--" not in args:
        print("사용법: python3 check_keywords.py <keyword1> ... -- <file1> ...")
        sys.exit(2)

    sep_idx = args.index("--")
    kw_args = args[:sep_idx]
    file_args = args[sep_idx + 1:]

    if not kw_args:
        print("❌ 키워드를 최소 1개 이상 지정해야 합니다.")
        sys.exit(2)

    missing_kws = check_keywords(file_args, kw_args)
    if missing_kws:
        print(f"❌ FAIL: 누락된 키워드 → {missing_kws}")
        sys.exit(1)
    else:
        print(f"✅ PASS: 모든 키워드({kw_args})가 파일 집합에 존재합니다.")
        sys.exit(0)
