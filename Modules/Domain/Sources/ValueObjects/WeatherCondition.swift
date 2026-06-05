//
//  WeatherCondition.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

/// 날씨 상태 Value Object.
///
/// 항상 함께 다니는 두 원시값(아이콘 코드 + 설명)을 하나의 개념으로 묶는다.
/// `iconCode`는 외부 제공자(OpenWeatherMap) 코드이며, SF Symbol 매핑은 표현 계층의 책임이다.
public struct WeatherCondition: Equatable, Sendable {
    /// 날씨 제공자 아이콘 코드 (e.g. "01d").
    public let iconCode: String
    /// 사람이 읽는 상태 설명 (e.g. "맑음").
    public let description: String

    public init(iconCode: String, description: String) {
        self.iconCode = iconCode
        self.description = description
    }
}
