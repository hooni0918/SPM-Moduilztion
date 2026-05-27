//
//  FetchForecastUseCase.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

import Core

/// 특정 도시의 5일 예보를 가져오는 유스케이스.
public struct FetchForecastUseCase: Sendable {
    private let repository: any WeatherRepository

    public init(repository: some WeatherRepository) {
        self.repository = repository
    }

    /// - Parameter cityName: 검색할 도시명.
    /// - Throws: `WeatherError.cityNotFound` 도시명 유효성 실패 시.
    public func execute(cityName: String) async throws -> Forecast {
        guard cityName.isValidCityQuery else {
            throw WeatherError.cityNotFound
        }
        return try await repository.fetchForecast(cityName: cityName.trimmed)
    }
}
