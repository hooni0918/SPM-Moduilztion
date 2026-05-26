import Testing
@testable import FeatureWeather
import Domain
import Foundation

/// WeatherViewModel 테스트
@Suite("WeatherViewModel 테스트")
struct WeatherViewModelTests {
    let seoulCity = City(name: "Seoul", country: "KR", latitude: 37.5665, longitude: 126.9780)

    /// 해피패스: loadWeather 호출 후 .loaded 상태가 되어야 함
    @Test("날씨 로드 성공 시 .loaded 상태가 되어야 함")
    @MainActor
    func loadWeatherSetsLoadedState() async {
        let mockRepo = MockWeatherRepo()
        let useCase = FetchWeatherUseCase(repository: mockRepo)
        let viewModel = WeatherViewModel(city: seoulCity, fetchWeatherUseCase: useCase)

        await viewModel.loadWeather()

        if case .loaded(let weather, _) = viewModel.state {
            #expect(weather.cityName == "Seoul")
        } else {
            Issue.record("Expected .loaded state but got \(viewModel.state)")
        }
    }

    /// 엣지 케이스: Repository 에러 시 .error 상태가 되어야 함
    @Test("날씨 로드 실패 시 .error 상태가 되어야 함")
    @MainActor
    func loadWeatherSetsErrorStateOnFailure() async {
        let mockRepo = FailingWeatherRepo()
        let useCase = FetchWeatherUseCase(repository: mockRepo)
        let viewModel = WeatherViewModel(city: seoulCity, fetchWeatherUseCase: useCase)

        await viewModel.loadWeather()

        if case .error(_) = viewModel.state {
            #expect(Bool(true))
        } else {
            Issue.record("Expected .error state but got \(viewModel.state)")
        }
    }
}

// MARK: - Mocks

final class MockWeatherRepo: WeatherRepository {
    func searchCities(query: String) async throws -> [City] { [] }

    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        CurrentWeather(temperature: 22.0, feelsLike: 20.0, tempMax: 24.0, tempMin: 18.0, description: "맑음", iconCode: "01d", cityName: "Seoul")
    }

    func fetchForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay] {
        [ForecastDay(date: Date(), highTemperature: 24.0, lowTemperature: 18.0, iconCode: "01d", description: "맑음")]
    }
}

final class FailingWeatherRepo: WeatherRepository {
    func searchCities(query: String) async throws -> [City] { [] }

    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        throw URLError(.notConnectedToInternet)
    }

    func fetchForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay] {
        throw URLError(.notConnectedToInternet)
    }
}
