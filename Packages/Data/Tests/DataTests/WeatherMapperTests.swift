//
//  WeatherMapperTests.swift
//  DataTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import Data
import Domain
import Foundation

@Suite("WeatherMapper")
struct WeatherMapperTests {

    // MARK: - happy path

    @Test("happy: CurrentWeatherDTO → CurrentWeather 변환 정확성")
    func currentWeatherDTO_toDomain_mapsCorrectly() throws {
        let dto = CurrentWeatherDTO(
            name: "Seoul",
            main: .init(temp: 25.5, humidity: 70),
            weather: [.init(description: "맑음", icon: "01d")],
            dt: 1000
        )
        let entity = try WeatherMapper.toDomain(dto)
        #expect(entity.city.value == "Seoul")
        #expect(entity.temperature.celsius == 25.5)
        #expect(entity.humidity.percentage == 70)
        #expect(entity.condition.description == "맑음")
        #expect(entity.condition.iconCode == "01d")
        #expect(entity.measuredAt == Date(timeIntervalSince1970: 1000))
    }

    @Test("happy: ForecastDTO → Forecast 변환 정확성")
    func forecastDTO_toDomain_mapsCorrectly() throws {
        let dto = ForecastDTO(
            city: .init(name: "Tokyo"),
            list: [
                .init(dt: 86400, main: .init(temp: 20.0), weather: [.init(description: "흐림", icon: "04d")]),
                .init(dt: 172800, main: .init(temp: 18.5), weather: [.init(description: "비", icon: "10d")]),
            ]
        )
        let forecast = try WeatherMapper.toDomain(dto)
        #expect(forecast.city.value == "Tokyo")
        #expect(forecast.items.count == 2)
        #expect(forecast.items[0].temperature.celsius == 20.0)
        #expect(forecast.items[1].condition.iconCode == "10d")
    }

    // MARK: - failure path

    @Test("failure: weather 배열이 비어 있으면 description은 빈 문자열")
    func currentWeatherDTO_emptyWeatherArray_descriptionIsEmpty() throws {
        let dto = CurrentWeatherDTO(
            name: "Unknown",
            main: .init(temp: 0.0, humidity: 0),
            weather: [],
            dt: 0
        )
        let entity = try WeatherMapper.toDomain(dto)
        #expect(entity.condition.description == "")
        #expect(entity.condition.iconCode == "")
    }

    @Test("failure: ForecastDTO list 비어 있으면 items 빈 배열")
    func forecastDTO_emptyList_returnsEmptyItems() throws {
        let dto = ForecastDTO(city: .init(name: "Empty"), list: [])
        let forecast = try WeatherMapper.toDomain(dto)
        #expect(forecast.items.isEmpty)
    }

    @Test("failure: 범위 밖 습도는 invalidHumidity로 매핑 실패")
    func currentWeatherDTO_invalidHumidity_throws() throws {
        let dto = CurrentWeatherDTO(
            name: "Seoul",
            main: .init(temp: 20.0, humidity: 150),
            weather: [.init(description: "맑음", icon: "01d")],
            dt: 0
        )
        #expect(throws: DomainError.invalidHumidity(150)) {
            _ = try WeatherMapper.toDomain(dto)
        }
    }
}
