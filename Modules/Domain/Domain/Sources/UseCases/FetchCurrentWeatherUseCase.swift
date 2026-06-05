//
//  FetchCurrentWeatherUseCase.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

/// 특정 도시의 현재 날씨를 가져오는 유스케이스.
/// Repository 프로토콜에만 의존하여 테스트가 용이하다.
public struct FetchCurrentWeatherUseCase: Sendable {
    private let repository: any WeatherRepository

    public init(repository: some WeatherRepository) {
        self.repository = repository
    }

    /// - Parameter cityName: 검색할 도시명(정규화 전 원본). UI 경계에서는 원시 String을 받는다.
    /// - Throws: `DomainError.invalidCityName` 도시명이 도메인 규칙을 만족하지 못할 때.
    public func execute(cityName: String) async throws -> CurrentWeather {
        // 검증 = CityName Value Object 생성. 규칙 위반이면 여기서 throw.
        let city = try CityName(cityName)
        return try await repository.fetchCurrentWeather(city: city)
    }
}
