#!/usr/bin/env python3
"""
test_docs_step_integration.py
Sub-AC 13.3.2 / Sub-AC 2: docs/step-XX 파일 집합 통합 검증

설계 의도:
  - Sub-AC 1의 check_keywords 함수를 실제 저장소의 docs/step-XX 파일들에 적용한다.
  - Core·Networking·Domain·Data·DesignSystem·FeatureSearch·FeatureWeather
    7개 모듈 키워드가 파일 집합 전체에서 최소 1회 이상 등장함을 assert한다.
  - 단위 테스트(test_check_keywords.py)와 달리 임시 파일이 아닌 저장소의 실제 파일을
    대상으로 하여, 문서가 실제로 갱신되지 않았을 때 즉시 실패하도록 설계한다.

대안 및 트레이드오프:
  ┌──────────────────────────────────┬───────────────────────────────┬──────────────────────────────────┐
  │ 방법                              │ 장점                          │ 단점                             │
  ├──────────────────────────────────┼───────────────────────────────┼──────────────────────────────────┤
  │ 실제 저장소 경로 사용(채택)        │ 문서 회귀 즉시 감지            │ 경로가 저장소에 종속됨            │
  │ 환경변수로 경로 주입              │ 이식성 높음                    │ 설정 복잡, CI 의존성 증가         │
  │ 임시 파일 복사 후 테스트          │ 격리성 높음                    │ 실제 파일과 괴리 발생 가능        │
  └──────────────────────────────────┴───────────────────────────────┴──────────────────────────────────┘
  → 이 테스트는 저장소 루트를 기준으로 실제 파일을 참조한다.
    경로는 이 스크립트 파일 위치(__file__)를 기준으로 동적으로 계산하여
    저장소 어느 위치에서 실행해도 올바르게 동작하도록 한다.

사용법:
  python3 test_docs_step_integration.py
  python3 -m unittest test_docs_step_integration -v
  # scripts/ 디렉터리 내에서 실행하거나, 저장소 루트에서 실행해도 동작한다.
"""

from __future__ import annotations

import os
import sys
import unittest
from pathlib import Path

# scripts/ 디렉터리가 sys.path에 없으면 추가하여 check_keywords 를 import 가능하게 한다.
_SCRIPTS_DIR = Path(__file__).resolve().parent
if str(_SCRIPTS_DIR) not in sys.path:
    sys.path.insert(0, str(_SCRIPTS_DIR))

from check_keywords import check_keywords  # noqa: E402

# 저장소 루트: 이 파일은 <repo_root>/scripts/ 에 위치한다.
_REPO_ROOT = _SCRIPTS_DIR.parent

# 검증 대상 키워드: 7개 SPM 모듈 이름
_MODULE_KEYWORDS: list[str] = [
    "Core",
    "Networking",
    "Domain",
    "Data",
    "DesignSystem",
    "FeatureSearch",
    "FeatureWeather",
]


def _collect_step_files(repo_root: Path) -> list[str]:
    """
    repo_root/docs/ 디렉터리에서 step-XX.md 패턴 파일 경로를 수집한다.

    Returns:
        step-XX.md 파일의 절대 경로 문자열 목록 (정렬됨).
        docs/ 가 없거나 일치 파일이 없으면 빈 리스트를 반환한다.
    """
    import re

    docs_dir = repo_root / "docs"
    if not docs_dir.is_dir():
        return []

    pattern = re.compile(r"^step-\d{2,}\.md$")
    matched = sorted(
        str(docs_dir / entry)
        for entry in os.listdir(docs_dir)
        if pattern.match(entry)
    )
    return matched


class DocsStepIntegrationTests(unittest.TestCase):
    """
    Sub-AC 2 통합 테스트:
    실제 저장소의 docs/step-XX 파일 집합에 check_keywords 를 적용하여
    7개 모듈 키워드가 모두 존재하는지 검증한다.
    """

    # ── 클래스 수준 설정 ────────────────────────────────────────────────────

    @classmethod
    def setUpClass(cls) -> None:
        """테스트 시작 전 실제 step 파일 목록을 수집한다."""
        cls.step_files: list[str] = _collect_step_files(_REPO_ROOT)

    # ── happy path ──────────────────────────────────────────────────────────

    def test_step_files_exist(self) -> None:
        """
        [happy] docs/ 디렉터리에 step-XX.md 파일이 최소 1개 이상 존재해야 한다.

        시나리오:
          - docs/step-01.md ~ step-10.md 가 저장소에 작성되어 있다.
          - 파일 목록이 비어 있으면 이후 키워드 검증이 무의미하므로 사전 가드로 확인한다.
        """
        self.assertGreater(
            len(self.step_files),
            0,
            msg=(
                f"docs/ 디렉터리({_REPO_ROOT / 'docs'})에 step-XX.md 파일이 없습니다. "
                "튜토리얼 문서가 올바르게 생성되었는지 확인하세요."
            ),
        )

    def test_all_seven_module_keywords_present_in_step_files(self) -> None:
        """
        [happy] 실제 docs/step-XX 파일 집합에서 7개 모듈 키워드가 모두 발견되어야 한다.

        시나리오:
          - step-01.md ~ step-10.md 가 각 모듈(Core, Networking, Domain, Data,
            DesignSystem, FeatureSearch, FeatureWeather)에 대한 내용을 담고 있다.
          - check_keywords 를 적용했을 때 누락 키워드가 없어야 한다(빈 리스트 반환).

        이 테스트가 실패하면:
          - 누락된 키워드를 포함하는 튜토리얼 step 파일을 추가하거나 수정해야 한다.
        """
        missing = check_keywords(
            file_paths=self.step_files,
            keywords=_MODULE_KEYWORDS,
        )

        self.assertEqual(
            missing,
            [],
            msg=(
                f"docs/step-XX 파일 집합에서 다음 키워드가 누락되었습니다: {missing}\n"
                f"검사한 파일: {[Path(f).name for f in self.step_files]}\n"
                "해당 키워드가 최소 1개의 step 파일에 등장하도록 문서를 보완하세요."
            ),
        )

    def test_individual_keyword_coverage_report(self) -> None:
        """
        [happy] 각 키워드별로 등장 여부를 개별 확인하여 세부 커버리지를 보고한다.

        시나리오:
          - 7개 키워드 각각이 step 파일 집합에서 발견되는지 독립적으로 검사한다.
          - 모든 개별 검사가 통과해야 한다.
          - 이 테스트는 test_all_seven_module_keywords_present_in_step_files 와
            동일한 결과를 기대하지만, 어느 키워드가 문제인지 더 명확히 보고한다.
        """
        for keyword in _MODULE_KEYWORDS:
            with self.subTest(keyword=keyword):
                missing = check_keywords(
                    file_paths=self.step_files,
                    keywords=[keyword],
                )
                self.assertEqual(
                    missing,
                    [],
                    msg=(
                        f"키워드 '{keyword}'가 docs/step-XX 파일 집합에서 발견되지 않았습니다.\n"
                        f"검사한 파일: {[Path(f).name for f in self.step_files]}"
                    ),
                )

    # ── failure / edge-case path ────────────────────────────────────────────

    def test_nonexistent_keyword_reported_as_missing(self) -> None:
        """
        [failure] 존재하지 않는 가상 키워드는 누락 목록에 포함되어야 한다.

        시나리오:
          - 실제 step 파일 집합에 절대 등장하지 않을 키워드를 전달한다.
          - check_keywords 가 해당 키워드를 누락으로 정확히 식별하는지 확인한다.
          - 이 테스트는 통합 환경에서도 check_keywords 의 실패 감지 능력이
            정상 동작함을 보장한다.
        """
        IMPOSSIBLE_KEYWORD = "__KEYWORD_THAT_NEVER_EXISTS_IN_DOCS_XYZ9999__"

        missing = check_keywords(
            file_paths=self.step_files,
            keywords=[IMPOSSIBLE_KEYWORD],
        )

        self.assertIn(
            IMPOSSIBLE_KEYWORD,
            missing,
            msg=(
                f"가상 키워드 '{IMPOSSIBLE_KEYWORD}'가 누락 목록에 없습니다. "
                "check_keywords 의 실패 감지 로직을 확인하세요."
            ),
        )

    def test_empty_keyword_list_returns_empty_against_real_files(self) -> None:
        """
        [failure/edge] 키워드 목록이 비어 있으면 실제 파일 집합에 대해서도 빈 리스트를 반환해야 한다.

        시나리오:
          - 실제 step 파일들을 대상으로 빈 키워드 목록을 전달한다.
          - 누락 키워드가 없으므로 빈 리스트가 반환되어야 한다.
        """
        missing = check_keywords(
            file_paths=self.step_files,
            keywords=[],
        )

        self.assertEqual(
            missing,
            [],
            msg="키워드 목록이 비어 있으면 누락 키워드도 없어야 합니다.",
        )


if __name__ == "__main__":
    unittest.main(verbosity=2)
