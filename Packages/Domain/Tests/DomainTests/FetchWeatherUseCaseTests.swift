import Testing
@testable import Domain
import Foundation

/// FetchWeatherUseCase 테스트
@Suite("FetchWeatherUseCase 테스트")
struct FetchWeatherUseCaseTests {

    /// 해피패스: 도시 정보로 현재 날씨와 예보가 모두 반환되는지 확인
    @Test("도시 정보로 현재 날씨와 예보가 반환되어야 함")
    func fetchWeatherReturnsCurrentWeatherAndForecast() async throws {
        let mockRepository = MockWeatherRepository()
        let useCase = FetchWeatherUseCase(repository: mockRepository)
        let city = City(name: "Seoul", country: "KR", latitude: 37.5665, longitude: 126.9780)

        let (currentWeather, forecast) = try await useCase.execute(for: city)

        #expect(currentWeather.cityName == "Seoul")
        #expect(currentWeather.temperature == 20.0)
        _ = forecast // forecast is unused but validated as non-error
    }

    /// 엣지 케이스: Repository 에러가 UseCase로 전파되는지 확인
    @Test("Repository 에러가 UseCase를 통해 전파되어야 함")
    func repositoryErrorPropagates() async throws {
        let mockRepository = ErrorThrowingWeatherRepository()
        let useCase = FetchWeatherUseCase(repository: mockRepository)
        let city = City(name: "Seoul", country: "KR", latitude: 37.5665, longitude: 126.9780)

        await #expect(throws: (any Error).self) {
            _ = try await useCase.execute(for: city)
        }
    }
}

// MARK: - Mock

final class ErrorThrowingWeatherRepository: WeatherRepository {
    func searchCities(query: String) async throws -> [City] { [] }

    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather {
        throw TestError.intentional
    }

    func fetchForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay] {
        throw TestError.intentional
    }
}

enum TestError: Error {
    case intentional
}
