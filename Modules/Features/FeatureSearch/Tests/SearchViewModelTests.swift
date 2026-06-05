//
//  SearchViewModelTests.swift
//  FeatureSearchTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import FeatureSearch
import Domain

// MARK: - Mock Repository

final class MockSearchRepository: WeatherRepository, @unchecked Sendable {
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

@Suite("SearchViewModel")
@MainActor
struct SearchViewModelTests {

    func makeViewModel(
        result: Result<CurrentWeather, Error> = .success(.stub())
    ) -> SearchViewModel {
        let repo = MockSearchRepository(currentWeatherResult: result)
        let useCase = FetchCurrentWeatherUseCase(repository: repo)
        return SearchViewModel(fetchCurrentWeather: useCase)
    }

    // MARK: - happy path

    @Test("happy: 유효한 도시명 검색 → selectedCity 설정")
    func search_withValidCity_setsSelectedCity() async {
        let vm = makeViewModel(result: .success(.stub(cityName: "Seoul")))
        vm.query = "Seoul"
        await vm.search()
        #expect(vm.selectedCity == "Seoul")
        #expect(vm.errorMessage == nil)
    }

    @Test("happy: 검색 완료 후 isLoading은 false")
    func search_afterCompletion_isLoadingFalse() async {
        let vm = makeViewModel()
        vm.query = "Seoul"
        await vm.search()
        #expect(vm.isLoading == false)
    }

    @Test("happy: canSubmit은 2자 이상에서 true")
    func canSubmit_reflectsDomainRule() async {
        let vm = makeViewModel()
        vm.query = "S"
        #expect(vm.canSubmit == false)
        vm.query = "Seoul"
        #expect(vm.canSubmit == true)
    }

    // MARK: - failure path

    @Test("failure: 1자 도시명 → errorMessage 설정, selectedCity nil 유지")
    func search_withOneCharQuery_setsErrorMessage() async {
        let vm = makeViewModel()
        vm.query = "S"
        await vm.search()
        #expect(vm.errorMessage != nil)
        #expect(vm.selectedCity == nil)
    }

    @Test("failure: 빈 쿼리 → errorMessage 설정")
    func search_withEmptyQuery_setsErrorMessage() async {
        let vm = makeViewModel()
        vm.query = ""
        await vm.search()
        #expect(vm.errorMessage != nil)
    }

    @Test("failure: Repository 에러 → errorMessage 설정")
    func search_repositoryError_setsErrorMessage() async {
        let vm = makeViewModel(result: .failure(DomainError.cityNotFound))
        vm.query = "InvalidCity"
        await vm.search()
        #expect(vm.errorMessage != nil)
        #expect(vm.selectedCity == nil)
    }

    @Test("clear: 상태 초기화")
    func clear_resetsAllState() async {
        let vm = makeViewModel()
        vm.query = "Seoul"
        await vm.search()
        vm.clear()
        #expect(vm.query == "")
        #expect(vm.selectedCity == nil)
        #expect(vm.errorMessage == nil)
    }
}
