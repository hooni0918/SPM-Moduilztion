//
//  ForecastItem.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation

/// 5일 예보의 단일 항목 엔터티 (3시간 단위).
public struct ForecastItem: Equatable, Sendable {
    public let date: Date
    public let temperature: Temperature
    public let condition: WeatherCondition

    public init(
        date: Date,
        temperature: Temperature,
        condition: WeatherCondition
    ) {
        self.date = date
        self.temperature = temperature
        self.condition = condition
    }
}

public extension ForecastItem {
    static func stub(
        date: Date = Date(timeIntervalSince1970: 86400),
        temp: Double = 18.0,
        description: String = "흐림",
        iconCode: String = "04d"
    ) -> ForecastItem {
        ForecastItem(
            date: date,
            temperature: Temperature(celsius: temp),
            condition: WeatherCondition(iconCode: iconCode, description: description)
        )
    }
}

/// 5일(최대 40개 항목) 예보 컬렉션.
public struct Forecast: Equatable, Sendable {
    public let city: CityName
    public let items: [ForecastItem]

    public init(city: CityName, items: [ForecastItem]) {
        self.city = city
        self.items = items
    }
}

public extension Forecast {
    static func stub(cityName: String = "Seoul", count: Int = 5) -> Forecast {
        let items = (0..<count).map { i in
            ForecastItem.stub(date: Date(timeIntervalSince1970: Double(i) * 86400))
        }
        let city = (try? CityName(cityName)) ?? (try! CityName("Seoul"))
        return Forecast(city: city, items: items)
    }
}
