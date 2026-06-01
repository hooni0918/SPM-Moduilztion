//
//  CurrentWeather.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation

/// 현재 날씨 엔터티.
/// 원시값 대신 Value Object로 구성되어, 잘못된 상태(빈 도시명·범위 밖 습도)는 표현 불가능하다.
public struct CurrentWeather: Equatable, Sendable {
    /// 도시명.
    public let city: CityName
    /// 온도.
    public let temperature: Temperature
    /// 습도.
    public let humidity: Humidity
    /// 날씨 상태(아이콘 + 설명).
    public let condition: WeatherCondition
    /// 측정 시각.
    public let measuredAt: Date

    public init(
        city: CityName,
        temperature: Temperature,
        humidity: Humidity,
        condition: WeatherCondition,
        measuredAt: Date
    ) {
        self.city = city
        self.temperature = temperature
        self.humidity = humidity
        self.condition = condition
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
            city: (try? CityName(cityName)) ?? Self.fallbackCity,
            temperature: Temperature(celsius: temp),
            humidity: (try? Humidity(humidity)) ?? Self.fallbackHumidity,
            condition: WeatherCondition(iconCode: iconCode, description: description),
            measuredAt: measuredAt
        )
    }

    // 스텁이 잘못된 입력을 받아도 크래시하지 않도록 하는 안전한 기본값.
    private static var fallbackCity: CityName { try! CityName("Seoul") }
    private static var fallbackHumidity: Humidity { try! Humidity(0) }
}
