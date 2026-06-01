//
//  WeatherMapper.swift
//  Data
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation
import Domain

/// DTO → Domain 엔터티 변환 책임을 담당하는 순수 함수 집합.
/// Value Object 생성 시 도메인 불변식이 검증되므로 변환은 `throws`다.
enum WeatherMapper {

    static func toDomain(_ dto: CurrentWeatherDTO) throws -> CurrentWeather {
        CurrentWeather(
            city: try CityName(dto.name),
            temperature: Temperature(celsius: dto.main.temp),
            humidity: try Humidity(dto.main.humidity),
            condition: WeatherCondition(
                iconCode: dto.weather.first?.icon ?? "",
                description: dto.weather.first?.description ?? ""
            ),
            measuredAt: Date(timeIntervalSince1970: dto.dt)
        )
    }

    static func toDomain(_ dto: ForecastDTO) throws -> Forecast {
        let items = dto.list.map { item in
            ForecastItem(
                date: Date(timeIntervalSince1970: item.dt),
                temperature: Temperature(celsius: item.main.temp),
                condition: WeatherCondition(
                    iconCode: item.weather.first?.icon ?? "",
                    description: item.weather.first?.description ?? ""
                )
            )
        }
        return Forecast(city: try CityName(dto.city.name), items: items)
    }
}
