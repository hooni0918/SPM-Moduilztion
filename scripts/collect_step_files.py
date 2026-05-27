#!/usr/bin/env python3
"""
collect_step_files.py
지정된 베이스 디렉터리의 docs/ 하위에서 step-XX.md 패턴에 맞는 파일 목록을 수집한다.

설계 의도:
  - CI/CD나 스크립트에서 튜토리얼 문서 단계 파일이 올바르게 생성됐는지 검증하기 위해 사용.
  - step-XX.md 패턴은 정규식 r'^step-\\d{2,}\\.md$' 로 정의하여 step-01.md ~ step-99.md 등을
    모두 포함하고, step-.md / step-abc.md / README.md 등 패턴 불일치 파일은 제외한다.
  - 베이스 디렉터리 하위 docs/ 폴더가 없거나 비어 있으면 빈 리스트를 반환한다.

대안 및 트레이드오프:
  ┌──────────────────────────┬──────────────────────┬──────────────────────────────┐
  │ 방법                     │ 장점                 │ 단점                         │
  ├──────────────────────────┼──────────────────────┼──────────────────────────────┤
  │ glob("step-*.md")        │ 코드 간결            │ step-abc.md 같은 오탈자 허용  │
  │ 정규식 r'^step-\\d{2,}.md$' │ 엄격한 패턴 보장 │ 코드 약간 복잡               │
  │ 파일명 split/파싱        │ 유연성 최대          │ 유지보수 어려움              │
  └──────────────────────────┴──────────────────────┴──────────────────────────────┘
  → 정규식을 선택해 "숫자 2자리 이상" 규칙을 명확히 강제한다.
"""

from __future__ import annotations

import os
import re
from pathlib import Path

# step-XX.md 패턴: 하이픈 뒤에 숫자 2자리 이상, 확장자 .md
_STEP_PATTERN = re.compile(r"^step-\d{2,}\.md$")


def collect_step_files(base_dir: str | Path) -> list[Path]:
    """
    base_dir/docs/ 하위에서 step-XX.md 패턴 파일 목록을 수집한다.

    Args:
        base_dir: 프로젝트 루트 경로 (docs/ 폴더를 포함해야 함).

    Returns:
        step-XX.md 패턴에 일치하는 Path 객체의 정렬된 리스트.
        docs/ 디렉터리가 없거나 일치 파일이 없으면 빈 리스트를 반환한다.

    Examples:
        >>> files = collect_step_files("/path/to/project")
        >>> [f.name for f in files]
        ['step-01.md', 'step-02.md', 'step-03.md']
    """
    docs_dir = Path(base_dir) / "docs"

    if not docs_dir.is_dir():
        return []

    matched = [
        docs_dir / entry
        for entry in os.listdir(docs_dir)
        if _STEP_PATTERN.match(entry)
    ]

    return sorted(matched)


# ---------------------------------------------------------------------------
# 단위 테스트 (Sub-AC 2b)
# ---------------------------------------------------------------------------

import tempfile
import unittest


class CollectStepFilesTests(unittest.TestCase):
    """collect_step_files 함수에 대한 단위 테스트."""

    # ── 보조 메서드 ─────────────────────────────────────────────────────────

    def _make_docs(self, tmp: Path, filenames: list[str]) -> None:
        """tmp/docs/ 디렉터리를 만들고 지정 파일들을 생성한다."""
        docs = tmp / "docs"
        docs.mkdir(parents=True, exist_ok=True)
        for name in filenames:
            (docs / name).touch()

    # ── happy path ──────────────────────────────────────────────────────────

    def test_returns_step_files_when_present(self):
        """docs/ 에 step-XX.md 파일이 있으면 해당 파일 목록을 반환한다."""
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self._make_docs(root, ["step-01.md", "step-02.md", "step-10.md"])

            result = collect_step_files(root)

            names = [p.name for p in result]
            self.assertEqual(names, ["step-01.md", "step-02.md", "step-10.md"])

    def test_returns_sorted_list(self):
        """파일 시스템 순서에 무관하게 이름 기준 정렬된 목록을 반환한다."""
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            # 생성 순서를 역순으로
            self._make_docs(root, ["step-03.md", "step-01.md", "step-02.md"])

            result = collect_step_files(root)

            names = [p.name for p in result]
            self.assertEqual(names, ["step-01.md", "step-02.md", "step-03.md"])

    def test_returns_path_objects_under_docs(self):
        """반환값은 Path 객체이며 docs/ 하위 절대경로를 포함해야 한다."""
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self._make_docs(root, ["step-01.md"])

            result = collect_step_files(root)

            self.assertIsInstance(result[0], Path)
            self.assertTrue(str(result[0]).endswith("docs/step-01.md"))

    def test_single_step_file(self):
        """step 파일이 1개뿐이어도 길이 1의 리스트를 반환한다."""
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self._make_docs(root, ["step-07.md"])

            result = collect_step_files(root)

            self.assertEqual(len(result), 1)
            self.assertEqual(result[0].name, "step-07.md")

    # ── failure / edge-case path ────────────────────────────────────────────

    def test_returns_empty_when_docs_dir_absent(self):
        """docs/ 디렉터리 자체가 없으면 빈 리스트를 반환한다."""
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            # docs/ 디렉터리를 만들지 않음

            result = collect_step_files(root)

            self.assertEqual(result, [])

    def test_returns_empty_when_no_step_files(self):
        """docs/ 가 있어도 step-XX.md 파일이 없으면 빈 리스트를 반환한다."""
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self._make_docs(root, [])  # docs/ 는 있지만 파일 없음

            result = collect_step_files(root)

            self.assertEqual(result, [])

    def test_ignores_pattern_mismatch_files(self):
        """패턴 불일치 파일만 있을 때 빈 리스트를 반환한다."""
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self._make_docs(root, [
                "README.md",          # step-XX 아님
                "step-.md",           # 숫자 없음
                "step-abc.md",        # 숫자 아님
                "step-1.md",          # 1자리 (패턴: 2자리 이상)
                "step-01.txt",        # 확장자 불일치
                "STEP-01.MD",         # 대소문자 불일치
                "notes-01.md",        # 접두사 불일치
            ])

            result = collect_step_files(root)

            self.assertEqual(result, [])

    def test_filters_only_mismatch_keeps_valid(self):
        """패턴 일치 파일과 불일치 파일이 혼재하면 일치 파일만 반환한다."""
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self._make_docs(root, [
                "step-01.md",   # 일치
                "README.md",    # 불일치
                "step-02.md",   # 일치
                "step-abc.md",  # 불일치
            ])

            result = collect_step_files(root)

            names = [p.name for p in result]
            self.assertEqual(names, ["step-01.md", "step-02.md"])

    def test_accepts_string_path(self):
        """base_dir를 str로 전달해도 동작한다."""
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            self._make_docs(root, ["step-05.md"])

            result = collect_step_files(str(root))  # str 타입 전달

            self.assertEqual(len(result), 1)
            self.assertEqual(result[0].name, "step-05.md")


if __name__ == "__main__":
    unittest.main(verbosity=2)
