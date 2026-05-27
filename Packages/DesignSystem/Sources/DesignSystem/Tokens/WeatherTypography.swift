//
//  WeatherTypography.swift
//  DesignSystem
//
//  Created by 이지훈 on 5/27/26.
//

import SwiftUI

/// 날씨 앱 타이포그래피 토큰.
public enum WeatherTypography {
    /// 대형 온도 표시 (e.g. 22°)
    public static let temperature = Font.system(size: 72, weight: .thin)
    /// 도시명
    public static let cityName = Font.system(size: 28, weight: .semibold)
    /// 날씨 설명
    public static let description = Font.system(size: 16, weight: .regular)
    /// 예보 카드 날짜
    public static let forecastDate = Font.system(size: 14, weight: .medium)
    /// 예보 카드 온도
    public static let forecastTemp = Font.system(size: 18, weight: .semibold)
    /// 부가 정보 (습도 등)
    public static let caption = Font.system(size: 13, weight: .regular)
}
