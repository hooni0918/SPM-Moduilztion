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
    public let temperatureCelsius: Double
    public let description: String
    public let iconCode: String

    public init(
        date: Date,
        temperatureCelsius: Double,
        description: String,
        iconCode: String
    ) {
        self.date = date
        self.temperatureCelsius = temperatureCelsius
        self.description = description
        self.iconCode = iconCode
    }
}

public extension ForecastItem {
    static func stub(
        date: Date = Date(timeIntervalSince1970: 86400),
        temp: Double = 18.0,
        description: String = "흐림",
        iconCode: String = "04d"
    ) -> ForecastItem {
        ForecastItem(date: date, temperatureCelsius: temp, description: description, iconCode: iconCode)
    }
}

/// 5일(최대 40개 항목) 예보 컬렉션.
public struct Forecast: Equatable, Sendable {
    public let cityName: String
    public let items: [ForecastItem]

    public init(cityName: String, items: [ForecastItem]) {
        self.cityName = cityName
        self.items = items
    }
}

public extension Forecast {
    static func stub(cityName: String = "Seoul", count: Int = 5) -> Forecast {
        let items = (0..<count).map { i in
            ForecastItem.stub(date: Date(timeIntervalSince1970: Double(i) * 86400))
        }
        return Forecast(cityName: cityName, items: items)
    }
}
