//
//  WeatherRepositoryImplTests.swift
//  DataTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import Data
import Core
import Domain
import Networking
import Foundation

// MARK: - Mock HTTPClient

final class MockHTTPClient: HTTPClient, @unchecked Sendable {
    var responseData: Data = Data()
    var errorToThrow: WeatherError?

    func perform<T: Decodable & Sendable>(_ request: URLRequest) async throws -> T {
        if let error = errorToThrow {
            throw error
        }
        return try JSONDecoder().decode(T.self, from: responseData)
    }
}

// MARK: - Test Fixtures

let currentWeatherJSON = """
{
  "name": "Seoul",
  "main": { "temp": 22.0, "humidity": 65 },
  "weather": [{ "description": "맑음", "icon": "01d" }],
  "dt": 1700000000
}
""".data(using: .utf8)!

let forecastJSON = """
{
  "city": { "name": "Seoul" },
  "list": [
    { "dt": 1700000000, "main": { "temp": 20.0 }, "weather": [{ "description": "맑음", "icon": "01d" }] },
    { "dt": 1700086400, "main": { "temp": 18.0 }, "weather": [{ "description": "흐림", "icon": "04d" }] }
  ]
}
""".data(using: .utf8)!

// MARK: - Tests

@Suite("WeatherRepositoryImpl")
struct WeatherRepositoryImplTests {

    // MARK: - happy path

    @Test("happy: 현재 날씨 요청 성공 → CurrentWeather 반환")
    func fetchCurrentWeather_success_returnsMappedEntity() async throws {
        let mockClient = MockHTTPClient()
        mockClient.responseData = currentWeatherJSON
        let repo = WeatherRepositoryImpl(httpClient: mockClient, apiKey: "testkey")
        let weather = try await repo.fetchCurrentWeather(cityName: "Seoul")
        #expect(weather.cityName == "Seoul")
        #expect(weather.temperatureCelsius == 22.0)
        #expect(weather.humidity == 65)
    }

    @Test("happy: 예보 요청 성공 → Forecast 반환")
    func fetchForecast_success_returnsMappedForecast() async throws {
        let mockClient = MockHTTPClient()
        mockClient.responseData = forecastJSON
        let repo = WeatherRepositoryImpl(httpClient: mockClient, apiKey: "testkey")
        let forecast = try await repo.fetchForecast(cityName: "Seoul")
        #expect(forecast.cityName == "Seoul")
        #expect(forecast.items.count == 2)
    }

    // MARK: - failure path

    @Test("failure: 404 에러가 cityNotFound로 전파")
    func fetchCurrentWeather_404_throwsCityNotFound() async throws {
        let mockClient = MockHTTPClient()
        mockClient.errorToThrow = .cityNotFound
        let repo = WeatherRepositoryImpl(httpClient: mockClient, apiKey: "testkey")
        await #expect(throws: WeatherError.cityNotFound) {
            try await repo.fetchCurrentWeather(cityName: "InvalidCity")
        }
    }

    @Test("failure: 네트워크 에러 전파")
    func fetchForecast_networkError_propagates() async throws {
        let mockClient = MockHTTPClient()
        mockClient.errorToThrow = .networkFailure(statusCode: 503)
        let repo = WeatherRepositoryImpl(httpClient: mockClient, apiKey: "testkey")
        await #expect(throws: WeatherError.networkFailure(statusCode: 503)) {
            try await repo.fetchForecast(cityName: "Seoul")
        }
    }
}
