//
//  CurrentWeather.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation

/// 현재 날씨 엔터티.
/// JSON 어노테이션 없이 순수 Swift 구조체로 정의 — Domain은 직렬화 형식에 의존하지 않는다.
public struct CurrentWeather: Equatable, Sendable {
    /// 도시 이름 (API 응답 그대로).
    public let cityName: String
    /// 섭씨 온도.
    public let temperatureCelsius: Double
    /// 습도 (0–100%).
    public let humidity: Int
    /// 날씨 상태 설명 (e.g. "구름 많음").
    public let description: String
    /// OpenWeatherMap 아이콘 코드 (e.g. "01d").
    public let iconCode: String
    /// 측정 시각.
    public let measuredAt: Date

    public init(
        cityName: String,
        temperatureCelsius: Double,
        humidity: Int,
        description: String,
        iconCode: String,
        measuredAt: Date
    ) {
        self.cityName = cityName
        self.temperatureCelsius = temperatureCelsius
        self.humidity = humidity
        self.description = description
        self.iconCode = iconCode
        self.measuredAt = measuredAt
    }
}

public extension CurrentWeather {
    /// 테스트 및 프리뷰용 스텁 인스턴스.
    static func stub(
        cityName: String = "Seoul",
        temp: Double = 22.0,
        humidity: Int = 60,
        description: String = "맑음",
        iconCode: String = "01d",
        measuredAt: Date = Date(timeIntervalSince1970: 0)
    ) -> CurrentWeather {
        CurrentWeather(
            cityName: cityName,
            temperatureCelsius: temp,
            humidity: humidity,
            description: description,
            iconCode: iconCode,
            measuredAt: measuredAt
        )
    }
}
