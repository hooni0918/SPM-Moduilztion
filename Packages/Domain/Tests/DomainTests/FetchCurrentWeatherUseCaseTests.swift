//
//  FetchCurrentWeatherUseCaseTests.swift
//  DomainTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import Domain

// MARK: - Mock

final class MockWeatherRepository: WeatherRepository, @unchecked Sendable {
    let currentWeatherResult: Result<CurrentWeather, Error>
    let forecastResult: Result<Forecast, Error>

    init(
        currentWeatherResult: Result<CurrentWeather, Error> = .success(.stub()),
        forecastResult: Result<Forecast, Error> = .success(.stub())
    ) {
        self.currentWeatherResult = currentWeatherResult
        self.forecastResult = forecastResult
    }

    func fetchCurrentWeather(city: CityName) async throws -> CurrentWeather {
        try currentWeatherResult.get()
    }

    func fetchForecast(city: CityName) async throws -> Forecast {
        try forecastResult.get()
    }
}

// MARK: - Tests

@Suite("FetchCurrentWeatherUseCase")
struct FetchCurrentWeatherUseCaseTests {

    // MARK: - happy path

    @Test("happy: 유효한 도시명으로 현재 날씨 반환")
    func execute_withValidCity_returnsWeather() async throws {
        let mock = MockWeatherRepository(
            currentWeatherResult: .success(.stub(cityName: "Seoul"))
        )
        let useCase = FetchCurrentWeatherUseCase(repository: mock)
        let weather = try await useCase.execute(cityName: "Seoul")
        #expect(weather.city.value == "Seoul")
    }

    @Test("happy: 앞뒤 공백이 있는 도시명도 정상 처리")
    func execute_withPaddedCityName_trimsAndReturns() async throws {
        let mock = MockWeatherRepository()
        let useCase = FetchCurrentWeatherUseCase(repository: mock)
        let weather = try await useCase.execute(cityName: "  Seoul  ")
        #expect(weather.city.value == "Seoul")
    }

    // MARK: - failure path

    @Test("failure: 1자 도시명은 invalidCityName 에러")
    func execute_withOneCharCity_throwsInvalidCityName() async throws {
        let mock = MockWeatherRepository()
        let useCase = FetchCurrentWeatherUseCase(repository: mock)
        await #expect(throws: DomainError.invalidCityName) {
            try await useCase.execute(cityName: "S")
        }
    }

    @Test("failure: 빈 문자열은 invalidCityName 에러")
    func execute_withEmptyCity_throwsInvalidCityName() async throws {
        let mock = MockWeatherRepository()
        let useCase = FetchCurrentWeatherUseCase(repository: mock)
        await #expect(throws: DomainError.invalidCityName) {
            try await useCase.execute(cityName: "")
        }
    }

    @Test("failure: Repository 에러가 그대로 전파됨")
    func execute_repositoryThrows_propagatesError() async throws {
        let mock = MockWeatherRepository(
            currentWeatherResult: .failure(DomainError.cityNotFound)
        )
        let useCase = FetchCurrentWeatherUseCase(repository: mock)
        await #expect(throws: DomainError.cityNotFound) {
            try await useCase.execute(cityName: "Seoul")
        }
    }
}
