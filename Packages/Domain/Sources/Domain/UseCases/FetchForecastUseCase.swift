//
//  FetchForecastUseCase.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

/// 특정 도시의 5일 예보를 가져오는 유스케이스.
public struct FetchForecastUseCase: Sendable {
    private let repository: any WeatherRepository

    public init(repository: some WeatherRepository) {
        self.repository = repository
    }

    /// - Parameter cityName: 검색할 도시명(정규화 전 원본).
    /// - Throws: `DomainError.invalidCityName` 도시명이 도메인 규칙을 만족하지 못할 때.
    public func execute(cityName: String) async throws -> Forecast {
        let city = try CityName(cityName)
        return try await repository.fetchForecast(city: city)
    }
}
