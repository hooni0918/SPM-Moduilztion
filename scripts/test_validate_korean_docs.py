#!/usr/bin/env python3
"""
test_validate_korean_docs.py
validate_korean_docs.sh 통합 테스트 (Sub-AC 2c)

설계 의도:
  - validate_korean_docs.sh 의 실제 프로세스 종료 코드를 subprocess 로 확인한다.
  - 임시 디렉터리를 생성하여 실제 docs/step-XX.md 파일을 만든 뒤 스크립트를 실행,
    기대 종료 코드와 비교하는 블랙박스 방식 통합 테스트다.

테스트 시나리오:
  happy 경로:
    - 모든 step 파일에 한국어 포함 → exit 0
    - 한국어 비율 낮아도(단 1자 이상) → exit 0

  failure 경로:
    - step 파일 전체가 영어만 → exit 1
    - step 파일이 하나라도 한국어 없음(나머지는 있어도) → exit 1
    - step 파일 자체가 존재하지 않음 → exit 1
    - docs/ 디렉터리 자체가 없음 → exit 1
"""

from __future__ import annotations

import subprocess
import tempfile
import unittest
from pathlib import Path

# validate_korean_docs.sh 의 절대경로
_SCRIPT = Path(__file__).parent / "validate_korean_docs.sh"


# ---------------------------------------------------------------------------
# 보조 함수
# ---------------------------------------------------------------------------

def _make_docs(tmp: Path, files: dict[str, str]) -> None:
    """
    tmp/docs/ 폴더를 생성하고 {파일명: 내용} 딕셔너리로 파일을 만든다.
    """
    docs = tmp / "docs"
    docs.mkdir(parents=True, exist_ok=True)
    for name, content in files.items():
        (docs / name).write_text(content, encoding="utf-8")


def _run(project_root: Path) -> subprocess.CompletedProcess:
    """validate_korean_docs.sh 를 실행하고 CompletedProcess 를 반환한다."""
    return subprocess.run(
        ["bash", str(_SCRIPT), str(project_root)],
        capture_output=True,
        text=True,
    )


# ---------------------------------------------------------------------------
# 통합 테스트
# ---------------------------------------------------------------------------

class ValidateKoreanDocsIntegrationTests(unittest.TestCase):
    """validate_korean_docs.sh 의 종료 코드를 검증하는 통합 테스트."""

    # ── happy path ──────────────────────────────────────────────────────────

    def test_all_korean_files_exits_0(self):
        """
        happy: 모든 step 파일에 한국어가 포함된 경우 → exit 0.
        """
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _make_docs(root, {
                "step-01.md": "# 프로젝트 초기 설정\n이 단계에서는 Xcode 환경을 설정합니다.",
                "step-02.md": "# Core 모듈 구성\n공통 유틸리티와 익스텐션을 담습니다.",
                "step-03.md": "# Networking 모듈\nAPI 통신 레이어를 구성합니다.",
            })
            result = _run(root)
            self.assertEqual(
                result.returncode, 0,
                msg=f"stdout:\n{result.stdout}\nstderr:\n{result.stderr}",
            )

    def test_minimal_korean_one_char_exits_0(self):
        """
        happy: 파일에 한국어 문자가 단 1자라도 포함되면 → exit 0.
        """
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _make_docs(root, {
                # 파일 내용 대부분이 영어이지만 한국어 1자 포함
                "step-01.md": "# Step 01\nInitial setup. 끝",
            })
            result = _run(root)
            self.assertEqual(
                result.returncode, 0,
                msg=f"stdout:\n{result.stdout}\nstderr:\n{result.stderr}",
            )

    # ── failure path ─────────────────────────────────────────────────────────

    def test_all_english_files_exits_1(self):
        """
        failure: 모든 step 파일이 영어만으로 구성된 경우 → exit 1.
        """
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _make_docs(root, {
                "step-01.md": "# Project Setup\nThis step sets up Xcode environment.",
                "step-02.md": "# Core Module\nUtility extensions and base types.",
            })
            result = _run(root)
            self.assertEqual(
                result.returncode, 1,
                msg=f"stdout:\n{result.stdout}\nstderr:\n{result.stderr}",
            )

    def test_one_file_missing_korean_exits_1(self):
        """
        failure: step 파일 중 하나라도 한국어가 없으면 → exit 1.
        """
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _make_docs(root, {
                "step-01.md": "# 프로젝트 설정\n한국어가 포함된 파일입니다.",  # 한국어 있음
                "step-02.md": "# Module Setup\nEnglish only content here.",    # 한국어 없음
            })
            result = _run(root)
            self.assertEqual(
                result.returncode, 1,
                msg=f"stdout:\n{result.stdout}\nstderr:\n{result.stderr}",
            )

    def test_empty_step_files_exit_1(self):
        """
        failure: step 파일이 존재하지만 내용이 비어있으면 → exit 1.
        """
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            _make_docs(root, {
                "step-01.md": "",  # 빈 파일
            })
            result = _run(root)
            self.assertEqual(
                result.returncode, 1,
                msg=f"stdout:\n{result.stdout}\nstderr:\n{result.stderr}",
            )

    def test_no_step_files_exits_1(self):
        """
        failure: docs/ 디렉터리가 있지만 step-XX.md 파일이 없으면 → exit 1.
        """
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            docs = root / "docs"
            docs.mkdir()
            (docs / "README.md").write_text("# readme")  # step 패턴 불일치
            result = _run(root)
            self.assertEqual(
                result.returncode, 1,
                msg=f"stdout:\n{result.stdout}\nstderr:\n{result.stderr}",
            )

    def test_docs_dir_absent_exits_1(self):
        """
        failure: docs/ 디렉터리 자체가 없으면 → exit 1.
        """
        with tempfile.TemporaryDirectory() as tmp:
            root = Path(tmp)
            # docs/ 를 생성하지 않음
            result = _run(root)
            self.assertEqual(
                result.returncode, 1,
                msg=f"stdout:\n{result.stdout}\nstderr:\n{result.stderr}",
            )


if __name__ == "__main__":
    unittest.main(verbosity=2)
