//
//  WeatherMapper.swift
//  Data
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation
import Domain

/// DTO → Domain 엔터티 변환 책임을 담당하는 순수 함수 집합.
enum WeatherMapper {

    static func toDomain(_ dto: CurrentWeatherDTO) -> CurrentWeather {
        CurrentWeather(
            cityName: dto.name,
            temperatureCelsius: dto.main.temp,
            humidity: dto.main.humidity,
            description: dto.weather.first?.description ?? "",
            iconCode: dto.weather.first?.icon ?? "",
            measuredAt: Date(timeIntervalSince1970: dto.dt)
        )
    }

    static func toDomain(_ dto: ForecastDTO) -> Forecast {
        let items = dto.list.map { item in
            ForecastItem(
                date: Date(timeIntervalSince1970: item.dt),
                temperatureCelsius: item.main.temp,
                description: item.weather.first?.description ?? "",
                iconCode: item.weather.first?.icon ?? ""
            )
        }
        return Forecast(cityName: dto.city.name, items: items)
    }
}
