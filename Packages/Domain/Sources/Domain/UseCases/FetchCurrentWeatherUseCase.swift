//
//  FetchCurrentWeatherUseCase.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

import Core

/// 특정 도시의 현재 날씨를 가져오는 유스케이스.
/// Repository 프로토콜에만 의존하여 테스트가 용이하다.
public struct FetchCurrentWeatherUseCase: Sendable {
    private let repository: any WeatherRepository

    public init(repository: some WeatherRepository) {
        self.repository = repository
    }

    /// - Parameter cityName: 검색할 도시명 (공백 trim 후 최소 2자 이상).
    /// - Throws: `WeatherError.cityNotFound` 도시명이 너무 짧거나 찾을 수 없을 때.
    public func execute(cityName: String) async throws -> CurrentWeather {
        guard cityName.isValidCityQuery else {
            throw WeatherError.cityNotFound
        }
        return try await repository.fetchCurrentWeather(cityName: cityName.trimmed)
    }
}
