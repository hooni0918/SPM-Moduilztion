import SwiftUI

/// 앱 타이포그래피 시스템
public extension Font {
    /// 대형 온도 표시용 폰트
    static let temperatureLarge = Font.system(size: 72, weight: .thin)
    /// 중형 온도 표시용 폰트
    static let temperatureMedium = Font.system(size: 36, weight: .light)
    /// 날씨 설명 폰트
    static let weatherDescription = Font.system(size: 17, weight: .regular)
    /// 예보 날짜 폰트
    static let forecastDate = Font.system(size: 15, weight: .medium)
}
