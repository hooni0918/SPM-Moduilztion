import Testing
@testable import FeatureSearch
import Domain
import Core

/// SearchViewModel 테스트
/// Sub-AC 3: search(query:) 메서드가 .loaded([City]) 상태로 전이하는지 검증
@Suite("SearchViewModel 테스트")
struct SearchViewModelTests {

    // MARK: - search(query:) 직접 호출 테스트 (Sub-AC 3)

    /// 해피패스 (Sub-AC 3): search(query:) 호출 후 상태가 .loaded이고 목록이 비어있지 않아야 함
    @Test("search(query:) 호출 시 .loaded([City]) 상태로 전이되어야 함")
    @MainActor
    func searchTransitionsToLoadedState() async throws {
        // Given: 스텁 Use Case가 주입된 ViewModel
        let stubRepository = StubSuccessRepository()
        let useCase = SearchCityUseCase(repository: stubRepository)
        let viewModel = SearchViewModel(searchUseCase: useCase)

        // 초기 상태 확인
        #expect(viewModel.state == .idle)

        // When: search(query:) 직접 호출 (디바운스 없음)
        await viewModel.search(query: "Seoul")

        // Then: 상태가 .loaded이고 목록이 비어있지 않아야 함
        guard case .loaded(let cities) = viewModel.state else {
            Issue.record("상태가 .loaded여야 하지만 \(viewModel.state)이었습니다")
            return
        }
        #expect(cities.isEmpty == false, "도시 목록이 비어있으면 안 됩니다")
        #expect(cities.first?.name == "Seoul", "첫 번째 도시가 Seoul이어야 합니다")
    }

    /// 엣지 케이스 (Sub-AC 3): Use Case가 에러를 던지면 .error 상태로 전이해야 함
    @Test("search(query:) 실패 시 .error 상태로 전이되어야 함")
    @MainActor
    func searchTransitionsToErrorState() async throws {
        // Given: 실패하는 스텁 Use Case가 주입된 ViewModel
        let stubRepository = StubFailureRepository()
        let useCase = SearchCityUseCase(repository: stubRepository)
        let viewModel = SearchViewModel(searchUseCase: useCase)

        // When: search(query:) 호출 시 레포지토리가 에러 반환
        await viewModel.search(query: "Seoul")

        // Then: 상태가 .error여야 함
        guard case .error(let message) = viewModel.state else {
            Issue.record("상태가 .error여야 하지만 \(viewModel.state)이었습니다")
            return
        }
        #expect(message.isEmpty == false, "에러 메시지가 비어있으면 안 됩니다")
    }

    // MARK: - onQueryChanged 디바운스 테스트 (기존 호환)

    /// 해피패스: 2글자 이상 쿼리로 검색하면 결과가 반환되는지 확인
    @Test("유효한 쿼리로 검색하면 도시 목록이 반환되어야 함 (디바운스 경유)")
    @MainActor
    func validQueryPopulatesResults() async throws {
        let stubRepository = StubSuccessRepository()
        let useCase = SearchCityUseCase(repository: stubRepository)
        let viewModel = SearchViewModel(searchUseCase: useCase)

        viewModel.onQueryChanged("Seoul")
        // 디바운스 300ms 대기
        try await Task.sleep(for: .milliseconds(400))

        #expect(viewModel.searchResults.isEmpty == false)
        #expect(viewModel.errorMessage == nil)
    }

    /// 엣지 케이스: 1글자 쿼리는 검색을 수행하지 않아야 함
    @Test("1글자 쿼리는 idle 상태를 유지해야 함")
    @MainActor
    func shortQueryKeepsIdleState() async throws {
        let stubRepository = StubSuccessRepository()
        let useCase = SearchCityUseCase(repository: stubRepository)
        let viewModel = SearchViewModel(searchUseCase: useCase)

        await viewModel.search(query: "S")

        #expect(viewModel.state == .idle)
        #expect(viewModel.searchResults.isEmpty)
    }
}

// MARK: - Test Doubles (스텁)

/// 성공 스텁: 고정된 도시 목록을 반환
final class StubSuccessRepository: WeatherRepository, @unchecked Sendable {
    func searchCities(query: String) async throws -> [City] {
        [City(name: "Seoul", country: "KR", latitude: 37.5665, longitude: 126.9780)]
    }

    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        CurrentWeather(
            temperature: 20, feelsLike: 18, tempMax: 22, tempMin: 17,
            description: "맑음", iconCode: "01d", cityName: "Seoul"
        )
    }

    func fetchForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay] { [] }
}

/// 실패 스텁: 항상 networkFailure 에러를 던짐
final class StubFailureRepository: WeatherRepository, @unchecked Sendable {
    func searchCities(query: String) async throws -> [City] {
        throw AppError.networkFailure("연결 실패 (테스트용)")
    }

    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        throw AppError.networkFailure("연결 실패 (테스트용)")
    }

    func fetchForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay] {
        throw AppError.networkFailure("연결 실패 (테스트용)")
    }
}
