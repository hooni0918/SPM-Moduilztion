import Testing
@testable import FeatureSearch
import Domain

/// SearchViewModel 테스트
@Suite("SearchViewModel 테스트")
struct SearchViewModelTests {

    /// 해피패스: 2글자 이상 쿼리로 검색하면 결과가 반환되는지 확인
    @Test("유효한 쿼리로 검색하면 도시 목록이 반환되어야 함")
    @MainActor
    func validQueryPopulatesResults() async throws {
        let mockRepository = MockSearchRepository()
        let useCase = SearchCityUseCase(repository: mockRepository)
        let viewModel = SearchViewModel(searchUseCase: useCase)

        await viewModel.onQueryChanged("Seoul")
        // 디바운스 300ms 대기
        try await Task.sleep(for: .milliseconds(400))

        #expect(viewModel.searchResults.isEmpty == false)
        #expect(viewModel.errorMessage == nil)
    }

    /// 엣지 케이스: 1글자 쿼리는 검색을 수행하지 않아야 함
    @Test("1글자 쿼리는 빈 결과를 반환해야 함")
    @MainActor
    func shortQueryReturnsEmptyResults() async throws {
        let mockRepository = MockSearchRepository()
        let useCase = SearchCityUseCase(repository: mockRepository)
        let viewModel = SearchViewModel(searchUseCase: useCase)

        viewModel.onQueryChanged("S")
        try await Task.sleep(for: .milliseconds(400))

        #expect(viewModel.searchResults.isEmpty)
    }
}

// MARK: - Mock

final class MockSearchRepository: WeatherRepository {
    func searchCities(query: String) async throws -> [City] {
        [City(name: "Seoul", country: "KR", latitude: 37.5665, longitude: 126.9780)]
    }

    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        CurrentWeather(temperature: 20, feelsLike: 18, tempMax: 22, tempMin: 17, description: "맑음", iconCode: "01d", cityName: "Seoul")
    }

    func fetchForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay] { [] }
}
