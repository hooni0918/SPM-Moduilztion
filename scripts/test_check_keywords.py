#!/usr/bin/env python3
"""
test_check_keywords.py
check_keywords 함수에 대한 단위 테스트 (Sub-AC 13.3.1 / Sub-AC 1)

설계 의도:
  - check_keywords 함수가 mock 입력(실제 파일 생성 또는 모의 경로)으로 독립 실행될 수 있는지 검증한다.
  - happy path: 파일 집합에 모든 키워드가 존재하면 빈 리스트를 반환한다.
  - failure path: 하나 이상의 키워드가 누락되면 해당 키워드 목록을 반환한다.
  - tempfile.TemporaryDirectory 로 임시 파일을 생성하여 실제 I/O 경로를 검증한다.
  - 파일 시스템 없이 테스트하고 싶은 경우를 위해 존재하지 않는 경로 테스트도 포함한다.

대안 및 트레이드오프:
  ┌───────────────────────────┬─────────────────────────────┬────────────────────────────────┐
  │ 방법                       │ 장점                        │ 단점                           │
  ├───────────────────────────┼─────────────────────────────┼────────────────────────────────┤
  │ 실제 임시 파일 생성(채택)  │ 실제 I/O 경로까지 통합 검증  │ 테스트 속도가 약간 느림         │
  │ unittest.mock.patch        │ I/O 없이 순수 로직 검증     │ 실제 파일 읽기 오류 검출 불가   │
  │ StringIO 패치              │ 가벼움                      │ pathlib.Path 사용 시 패치 복잡   │
  └───────────────────────────┴─────────────────────────────┴────────────────────────────────┘
  → 임시 파일을 실제로 생성하는 방식을 채택한다.
    실제 파일을 사용하면 파일 읽기 인코딩·경로 처리 오류도 함께 검출할 수 있다.

사용법:
  python3 test_check_keywords.py
  python3 -m unittest test_check_keywords -v
"""

from __future__ import annotations

import tempfile
import unittest
from pathlib import Path

from check_keywords import check_keywords


class CheckKeywordsHappyTests(unittest.TestCase):
    """
    happy path 테스트:
    파일 집합에 모든 키워드가 존재하는 경우 빈 리스트를 반환해야 한다.
    """

    def test_all_keywords_present_returns_empty_list(self):
        """
        [happy] 파일 집합에 모든 키워드가 포함된 경우 → 빈 리스트 반환.

        시나리오:
          - README.md 에 "SwiftUI"와 "Clean Architecture"가 포함되어 있다.
          - check_keywords 는 두 키워드 모두 찾아서 빈 리스트를 반환해야 한다.
        """
        with tempfile.TemporaryDirectory() as tmp:
            readme = Path(tmp) / "README.md"
            readme.write_text(
                "# WeatherApp\n"
                "SwiftUI 기반의 날씨 앱입니다.\n"
                "Clean Architecture 를 적용하여 모듈을 분리합니다.\n",
                encoding="utf-8",
            )

            result = check_keywords(
                file_paths=[str(readme)],
                keywords=["SwiftUI", "Clean Architecture"],
            )

            self.assertEqual(
                result,
                [],
                msg="모든 키워드가 존재하므로 빈 리스트를 반환해야 합니다.",
            )

    def test_keywords_spread_across_multiple_files_returns_empty(self):
        """
        [happy] 키워드가 여러 파일에 분산되어 있어도 전체 집합에서 발견되면 → 빈 리스트 반환.

        시나리오:
          - file1.md 에 "iOS 17+"가 있고 file2.md 에 "Swift 6"가 있다.
          - 두 파일 경로를 함께 전달하면 두 키워드 모두 발견된다.
        """
        with tempfile.TemporaryDirectory() as tmp:
            file1 = Path(tmp) / "step-01.md"
            file2 = Path(tmp) / "step-02.md"
            file1.write_text("iOS 17+ 배포 타깃 설정 방법입니다.", encoding="utf-8")
            file2.write_text("Swift 6 strict concurrency 를 활성화합니다.", encoding="utf-8")

            result = check_keywords(
                file_paths=[str(file1), str(file2)],
                keywords=["iOS 17+", "Swift 6"],
            )

            self.assertEqual(
                result,
                [],
                msg="두 파일 합산 시 모든 키워드가 존재하므로 빈 리스트를 반환해야 합니다.",
            )

    def test_empty_keywords_list_returns_empty(self):
        """
        [happy] 검사할 키워드 목록이 비어 있으면 → 빈 리스트 반환 (누락 키워드 없음).
        """
        with tempfile.TemporaryDirectory() as tmp:
            readme = Path(tmp) / "README.md"
            readme.write_text("아무 내용이나 담겨 있습니다.", encoding="utf-8")

            result = check_keywords(
                file_paths=[str(readme)],
                keywords=[],
            )

            self.assertEqual(result, [], msg="키워드가 없으면 누락 키워드도 없어야 합니다.")


class CheckKeywordsFailureTests(unittest.TestCase):
    """
    failure path 테스트:
    파일 집합에 일부 키워드가 없는 경우 해당 키워드 목록을 반환해야 한다.
    """

    def test_missing_keyword_returns_its_name(self):
        """
        [failure] 파일 집합에 존재하지 않는 키워드가 있으면 → 해당 키워드 목록 반환.

        시나리오:
          - README.md 에 "SwiftUI"는 있지만 "Android"는 없다.
          - check_keywords 는 ["Android"] 를 반환해야 한다.
        """
        with tempfile.TemporaryDirectory() as tmp:
            readme = Path(tmp) / "README.md"
            readme.write_text(
                "# WeatherApp\nSwiftUI 기반 날씨 앱입니다.\n",
                encoding="utf-8",
            )

            result = check_keywords(
                file_paths=[str(readme)],
                keywords=["SwiftUI", "Android"],
            )

            self.assertEqual(
                result,
                ["Android"],
                msg="'Android' 키워드가 없으므로 ['Android'] 를 반환해야 합니다.",
            )

    def test_all_keywords_missing_returns_all(self):
        """
        [failure] 모든 키워드가 파일 집합에 없으면 → 모든 키워드 목록 반환.

        시나리오:
          - 파일에 "Apple", "Mango" 키워드가 전혀 없다.
          - check_keywords 는 ["Apple", "Mango"] 를 반환해야 한다.
        """
        with tempfile.TemporaryDirectory() as tmp:
            doc = Path(tmp) / "step-01.md"
            doc.write_text("# Clean Architecture\n의존성 방향에 대해 설명합니다.", encoding="utf-8")

            result = check_keywords(
                file_paths=[str(doc)],
                keywords=["Apple", "Mango"],
            )

            self.assertEqual(
                sorted(result),
                ["Apple", "Mango"],
                msg="두 키워드 모두 없으므로 두 키워드를 반환해야 합니다.",
            )

    def test_nonexistent_file_treats_as_empty_and_returns_missing(self):
        """
        [failure] 존재하지 않는 파일 경로는 빈 파일로 간주하여 키워드 누락으로 처리.

        시나리오:
          - 존재하지 않는 경로를 전달한다.
          - 파일 내용이 빈 문자열과 동일하므로 모든 키워드가 누락된다.
        """
        result = check_keywords(
            file_paths=["/nonexistent/path/that/does/not/exist.md"],
            keywords=["Composition Root", "DI"],
        )

        self.assertEqual(
            sorted(result),
            ["Composition Root", "DI"],
            msg="파일을 읽을 수 없으면 모든 키워드가 누락 처리되어야 합니다.",
        )

    def test_partial_match_not_counted_as_found(self):
        """
        [failure] 키워드 부분 문자열이 포함되어도 정확한 키워드 문자열이 없으면 누락 처리.

        시나리오:
          - 파일에 "Swift" 는 있지만 "Swift 6" 는 없다.
          - check_keywords 는 ["Swift 6"] 를 반환해야 한다.
        """
        with tempfile.TemporaryDirectory() as tmp:
            doc = Path(tmp) / "README.md"
            doc.write_text("Swift 언어로 개발합니다.", encoding="utf-8")

            result = check_keywords(
                file_paths=[str(doc)],
                keywords=["Swift 6"],
            )

            self.assertEqual(
                result,
                ["Swift 6"],
                msg="'Swift'가 있어도 'Swift 6'는 없으므로 누락 처리해야 합니다.",
            )


if __name__ == "__main__":
    unittest.main(verbosity=2)
