//
//  WeatherViewModelTests.swift
//  FeatureWeatherTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import FeatureWeather
import Domain
import Core

// MARK: - Mock Repository

final class MockWeatherRepo: WeatherRepository, @unchecked Sendable {
    let currentWeatherResult: Result<CurrentWeather, Error>
    let forecastResult: Result<Forecast, Error>

    init(
        currentWeather: Result<CurrentWeather, Error> = .success(.stub()),
        forecast: Result<Forecast, Error> = .success(.stub())
    ) {
        self.currentWeatherResult = currentWeather
        self.forecastResult = forecast
    }

    func fetchCurrentWeather(cityName: String) async throws -> CurrentWeather {
        try currentWeatherResult.get()
    }

    func fetchForecast(cityName: String) async throws -> Forecast {
        try forecastResult.get()
    }
}

// MARK: - Tests

@Suite("WeatherViewModel")
@MainActor
struct WeatherViewModelTests {

    func makeViewModel(
        cityName: String = "Seoul",
        currentWeather: Result<CurrentWeather, Error> = .success(.stub()),
        forecast: Result<Forecast, Error> = .success(.stub(count: 5))
    ) -> WeatherViewModel {
        let repo = MockWeatherRepo(currentWeather: currentWeather, forecast: forecast)
        return WeatherViewModel(
            cityName: cityName,
            fetchCurrentWeather: FetchCurrentWeatherUseCase(repository: repo),
            fetchForecast: FetchForecastUseCase(repository: repo)
        )
    }

    // MARK: - happy path

    @Test("happy: 날씨 로드 성공 → currentWeather 설정")
    func loadWeather_success_setsCurrentWeather() async {
        let vm = makeViewModel(currentWeather: .success(.stub(cityName: "Seoul")))
        await vm.loadWeather()
        #expect(vm.currentWeather?.cityName == "Seoul")
        #expect(vm.errorMessage == nil)
    }

    @Test("happy: 예보 로드 성공 → forecast 아이템 5개")
    func loadWeather_success_setsForecast() async {
        let vm = makeViewModel(forecast: .success(.stub(count: 5)))
        await vm.loadWeather()
        #expect(vm.forecast?.items.count == 5)
    }

    @Test("happy: 도시 전환 → cityName 업데이트")
    func switchCity_updatesCityName() async {
        let vm = makeViewModel(cityName: "Seoul")
        await vm.switchCity(to: "Tokyo")
        #expect(vm.cityName == "Tokyo")
    }

    // MARK: - failure path

    @Test("failure: 현재 날씨 에러 → errorMessage 설정")
    func loadWeather_currentWeatherFails_setsErrorMessage() async {
        let vm = makeViewModel(currentWeather: .failure(WeatherError.cityNotFound))
        await vm.loadWeather()
        #expect(vm.errorMessage != nil)
        #expect(vm.currentWeather == nil)
    }

    @Test("failure: 네트워크 에러 → errorMessage 에러 설명 포함")
    func loadWeather_networkError_setsErrorMessage() async {
        let vm = makeViewModel(currentWeather: .failure(WeatherError.networkFailure(statusCode: 500)))
        await vm.loadWeather()
        #expect(vm.errorMessage?.contains("500") == true)
    }

    @Test("failure: 예보 에러 → currentWeather는 여전히 표시")
    func loadWeather_forecastFails_currentWeatherStillShows() async {
        let vm = makeViewModel(
            currentWeather: .success(.stub(cityName: "Paris")),
            forecast: .failure(WeatherError.decodingFailure)
        )
        await vm.loadWeather()
        #expect(vm.currentWeather?.cityName == "Paris")
    }
}
