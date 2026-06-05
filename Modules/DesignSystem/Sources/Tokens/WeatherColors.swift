//
//  WeatherColors.swift
//  DesignSystem
//
//  Created by 이지훈 on 5/27/26.
//

import SwiftUI

/// 날씨 앱 색상 토큰.
/// 하드코딩 방지를 위해 단일 진실 원본(Single Source of Truth)으로 관리한다.
/// 에셋 카탈로그 없이 동작하도록 색상을 직접 정의한다.
public enum WeatherColors {
    /// 주요 텍스트/아이콘 색상 (흰색).
    public static let primary: Color = .white
    /// 앱 배경 색상 (파란 그라데이션 시작).
    public static let background: Color = Color(red: 0.1, green: 0.4, blue: 0.8)
    /// 카드 배경 색상 (반투명 흰색).
    public static let cardBackground: Color = Color.white.opacity(0.2)
    /// 보조 텍스트 색상 (반투명 흰색).
    public static let secondary: Color = Color.white.opacity(0.7)

    // 폴백은 위와 동일 — 하위 호환을 위해 유지
    public static let fallbackPrimary: Color = primary
    public static let fallbackBackground: Color = background
    public static let fallbackCard: Color = cardBackground
    public static let fallbackSecondary: Color = secondary
}
