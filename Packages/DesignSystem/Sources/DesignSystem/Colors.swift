import SwiftUI

/// 앱 색상 팔레트
/// 디자인 시스템의 색상 토큰 정의
public extension Color {
    /// 주요 배경색 (하늘색 그라디언트 시작)
    static let weatherPrimary = Color(red: 0.27, green: 0.51, blue: 0.86)
    /// 보조 배경색 (하늘색 그라디언트 끝)
    static let weatherSecondary = Color(red: 0.49, green: 0.73, blue: 0.98)
    /// 카드 배경색
    static let weatherCard = Color.white.opacity(0.2)
    /// 텍스트 기본색
    static let weatherText = Color.white
    /// 서브 텍스트색
    static let weatherSubtext = Color.white.opacity(0.8)
}
