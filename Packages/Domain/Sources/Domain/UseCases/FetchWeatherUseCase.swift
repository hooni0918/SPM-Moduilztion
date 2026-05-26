import Core

/// 날씨 정보 조회 유스케이스
public struct FetchWeatherUseCase: Sendable {
    private let repository: any WeatherRepository

    public init(repository: any WeatherRepository) {
        self.repository = repository
    }

    /// 현재 날씨와 예보를 동시에 조회
    /// - Parameter city: 날씨를 조회할 도시
    /// - Returns: (현재 날씨, 5일 예보) 튜플
    public func execute(for city: City) async throws -> (CurrentWeather, [ForecastDay]) {
        async let currentWeather = repository.fetchCurrentWeather(
            latitude: city.latitude,
            longitude: city.longitude
        )
        async let forecast = repository.fetchForecast(
            latitude: city.latitude,
            longitude: city.longitude
        )
        return try await (currentWeather, forecast)
    }
}
