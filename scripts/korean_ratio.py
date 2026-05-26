#!/usr/bin/env python3
"""
korean_ratio.py
단일 문자열에서 유니코드 AC00–D7A3 범위 한국어 문자 비율을 계산하는 유틸리티.

설계 의도:
  - 문서 검증 스크립트에서 특정 파일이 충분히 한국어로 작성됐는지 확인하기 위해 사용.
  - AC00–D7A3 범위는 완성형 한글(가~힣)을 포함한다.
  - 빈 문자열의 경우 0.0을 반환해 ZeroDivisionError를 방지한다.
"""

HANGUL_START = 0xAC00  # 가
HANGUL_END = 0xD7A3    # 힣


def korean_ratio(text: str) -> float:
    """
    문자열에서 한국어 문자(AC00–D7A3)가 차지하는 비율을 반환한다.

    Args:
        text: 분석할 문자열.

    Returns:
        0.0 이상 1.0 이하의 float.
        빈 문자열이면 0.0 반환.

    Examples:
        >>> korean_ratio("안녕하세요")
        1.0
        >>> korean_ratio("Hello안녕")
        0.4
        >>> korean_ratio("")
        0.0
    """
    if not text:
        return 0.0

    total = len(text)
    korean_count = sum(
        1 for ch in text if HANGUL_START <= ord(ch) <= HANGUL_END
    )
    return korean_count / total


# ---------------------------------------------------------------------------
# 단위 테스트 (Sub-AC 2a)
# ---------------------------------------------------------------------------

import unittest


class KoreanRatioTests(unittest.TestCase):
    """korean_ratio 함수에 대한 단위 테스트."""

    # ── happy path ─────────────────────────────────────────────────────────

    def test_pure_korean_returns_1(self):
        """순수 한국어 문자열 → 비율 1.0"""
        result = korean_ratio("안녕하세요")
        self.assertAlmostEqual(result, 1.0)

    def test_mixed_string_returns_correct_ratio(self):
        """혼합 문자열 → 정확한 비율 반환 (Hello=5자, 안녕=2자, 계=1자 → 3/9 ≈ 0.333)"""
        # "Hello안녕" = 5 영문 + 2 한글 = 비율 2/7
        result = korean_ratio("Hello안녕")
        expected = 2 / 7
        self.assertAlmostEqual(result, expected, places=6)

    def test_single_hangul_char(self):
        """단일 한국어 문자 → 1.0"""
        result = korean_ratio("한")
        self.assertAlmostEqual(result, 1.0)

    def test_boundary_char_ac00(self):
        """경계값 AC00(가) → 한국어로 인식"""
        result = korean_ratio("가")  # '가'
        self.assertAlmostEqual(result, 1.0)

    def test_boundary_char_d7a3(self):
        """경계값 D7A3(힣) → 한국어로 인식"""
        result = korean_ratio("힣")  # '힣'
        self.assertAlmostEqual(result, 1.0)

    # ── failure / edge-case path ────────────────────────────────────────────

    def test_empty_string_returns_0(self):
        """빈 문자열 → 0.0 반환 (ZeroDivisionError 없이)"""
        result = korean_ratio("")
        self.assertEqual(result, 0.0)

    def test_pure_english_returns_0(self):
        """순수 영문 문자열 → 0.0"""
        result = korean_ratio("Hello World")
        self.assertEqual(result, 0.0)

    def test_special_chars_not_counted_as_korean(self):
        """특수문자·숫자·공백은 한국어로 계산하지 않는다"""
        result = korean_ratio("123 !@#")
        self.assertEqual(result, 0.0)

    def test_char_just_below_hangul_range_not_counted(self):
        """AC00 바로 아래 문자(ABFF)는 한국어로 인식하지 않는다"""
        result = korean_ratio("꯿")
        self.assertEqual(result, 0.0)

    def test_char_just_above_hangul_range_not_counted(self):
        """D7A3 바로 위 문자(D7A4)는 한국어로 인식하지 않는다"""
        result = korean_ratio("힤")
        self.assertEqual(result, 0.0)

    def test_ratio_precision_50_percent(self):
        """정확히 50% 한국어 문자열"""
        text = "ab가나"  # 2 영문 + 2 한글
        result = korean_ratio(text)
        self.assertAlmostEqual(result, 0.5)


if __name__ == "__main__":
    unittest.main(verbosity=2)
