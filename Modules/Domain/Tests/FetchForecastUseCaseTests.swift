//
//  FetchForecastUseCaseTests.swift
//  DomainTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import Domain
import Foundation

@Suite("FetchForecastUseCase")
struct FetchForecastUseCaseTests {

    // MARK: - happy path

    @Test("happy: 유효한 도시명으로 예보 반환")
    func execute_withValidCity_returnsForecast() async throws {
        let stub = Forecast.stub(cityName: "Tokyo", count: 5)
        let mock = MockWeatherRepository(forecastResult: .success(stub))
        let useCase = FetchForecastUseCase(repository: mock)
        let forecast = try await useCase.execute(cityName: "Tokyo")
        #expect(forecast.city.value == "Tokyo")
        #expect(forecast.items.count == 5)
    }

    @Test("happy: 예보 아이템의 날짜가 오름차순으로 정렬")
    func execute_forecastItems_areSortedByDate() async throws {
        let items = (0..<3).map { i in
            ForecastItem.stub(date: Date(timeIntervalSince1970: Double(i) * 86400))
        }
        let stub = Forecast(city: try CityName("Berlin"), items: items)
        let mock = MockWeatherRepository(forecastResult: .success(stub))
        let useCase = FetchForecastUseCase(repository: mock)
        let forecast = try await useCase.execute(cityName: "Berlin")
        let dates = forecast.items.map { $0.date }
        #expect(dates == dates.sorted())
    }

    // MARK: - failure path

    @Test("failure: 짧은 도시명은 invalidCityName")
    func execute_withShortCity_throwsInvalidCityName() async throws {
        let mock = MockWeatherRepository()
        let useCase = FetchForecastUseCase(repository: mock)
        await #expect(throws: DomainError.invalidCityName) {
            try await useCase.execute(cityName: "A")
        }
    }

    @Test("failure: Repository 오류 전파")
    func execute_repositoryThrows_propagatesError() async throws {
        let mock = MockWeatherRepository(
            forecastResult: .failure(DomainError.weatherUnavailable(reason: "디코딩 실패"))
        )
        let useCase = FetchForecastUseCase(repository: mock)
        await #expect(throws: DomainError.self) {
            try await useCase.execute(cityName: "Seoul")
        }
    }
}
