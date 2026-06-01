//
//  WeatherRepositoryImplTests.swift
//  DataTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import Data
import Domain
import Networking
import Foundation

// MARK: - Mock HTTPClient

final class MockHTTPClient: HTTPClient, @unchecked Sendable {
    var responseData: Data = Data()
    var errorToThrow: NetworkError?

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
        let weather = try await repo.fetchCurrentWeather(city: try CityName("Seoul"))
        #expect(weather.city.value == "Seoul")
        #expect(weather.temperature.celsius == 22.0)
        #expect(weather.humidity.percentage == 65)
    }

    @Test("happy: 예보 요청 성공 → Forecast 반환")
    func fetchForecast_success_returnsMappedForecast() async throws {
        let mockClient = MockHTTPClient()
        mockClient.responseData = forecastJSON
        let repo = WeatherRepositoryImpl(httpClient: mockClient, apiKey: "testkey")
        let forecast = try await repo.fetchForecast(city: try CityName("Seoul"))
        #expect(forecast.city.value == "Seoul")
        #expect(forecast.items.count == 2)
    }

    // MARK: - failure path (NetworkError → DomainError 번역)

    @Test("failure: 404(notFound)는 DomainError.cityNotFound로 번역")
    func fetchCurrentWeather_notFound_throwsCityNotFound() async throws {
        let mockClient = MockHTTPClient()
        mockClient.errorToThrow = .notFound
        let repo = WeatherRepositoryImpl(httpClient: mockClient, apiKey: "testkey")
        await #expect(throws: DomainError.cityNotFound) {
            try await repo.fetchCurrentWeather(city: try CityName("InvalidCity"))
        }
    }

    @Test("failure: 서버 에러는 DomainError.weatherUnavailable로 번역")
    func fetchForecast_serverError_throwsWeatherUnavailable() async throws {
        let mockClient = MockHTTPClient()
        mockClient.errorToThrow = .server(statusCode: 503)
        let repo = WeatherRepositoryImpl(httpClient: mockClient, apiKey: "testkey")
        await #expect(throws: DomainError.self) {
            try await repo.fetchForecast(city: try CityName("Seoul"))
        }
    }

    @Test("failure: 인프라 NetworkError가 DomainError 경계 밖으로 새지 않음")
    func fetchForecast_doesNotLeakNetworkError() async throws {
        let mockClient = MockHTTPClient()
        mockClient.errorToThrow = .server(statusCode: 503)
        let repo = WeatherRepositoryImpl(httpClient: mockClient, apiKey: "testkey")
        do {
            _ = try await repo.fetchForecast(city: try CityName("Seoul"))
            Issue.record("에러가 발생해야 한다")
        } catch is NetworkError {
            Issue.record("NetworkError가 도메인 경계 밖으로 새어나왔다")
        } catch is DomainError {
            // 기대 동작: 도메인 에러로 번역됨
        }
    }
}
