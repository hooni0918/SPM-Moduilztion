import Testing
@testable import Domain

/// SearchCityUseCase 테스트
@Suite("SearchCityUseCase 테스트")
struct SearchCityUseCaseTests {

    /// 해피패스: 유효한 쿼리로 도시 목록이 반환되는지 확인
    @Test("2글자 이상 쿼리로 검색하면 도시 목록이 반환되어야 함")
    func validQueryReturnsCities() async throws {
        let mockRepository = MockWeatherRepository()
        let useCase = SearchCityUseCase(repository: mockRepository)

        let results = try await useCase.execute(query: "Seoul")

        #expect(results.count > 0)
        #expect(results.first?.name == "Seoul")
    }

    /// 엣지 케이스: 1글자 쿼리는 빈 목록을 반환해야 함
    @Test("1글자 쿼리로 검색하면 빈 목록이 반환되어야 함")
    func shortQueryReturnsEmpty() async throws {
        let mockRepository = MockWeatherRepository()
        let useCase = SearchCityUseCase(repository: mockRepository)

        let results = try await useCase.execute(query: "S")

        #expect(results.isEmpty)
    }
}

// MARK: - Mock

final class MockWeatherRepository: WeatherRepository {
    func searchCities(query: String) async throws -> [City] {
        return [
            City(name: "Seoul", country: "KR", latitude: 37.5665, longitude: 126.9780)
        ]
    }

    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        return CurrentWeather(
            temperature: 20.0,
            feelsLike: 18.0,
            tempMax: 22.0,
            tempMin: 17.0,
            description: "맑음",
            iconCode: "01d",
            cityName: "Seoul"
        )
    }

    func fetchForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay] {
        return []
    }
}
