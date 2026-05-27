//
//  WeatherRepositoryImpl.swift
//  Data
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation
import Core
import Domain
import Networking

/// `WeatherRepository` 프로토콜의 구체 구현체.
/// HTTPClient를 통해 네트워크 요청을 수행하고 DTO를 Domain 엔터티로 변환한다.
public final class WeatherRepositoryImpl: WeatherRepository {
    private let httpClient: any HTTPClient
    private let apiKey: String

    public init(httpClient: some HTTPClient, apiKey: String) {
        self.httpClient = httpClient
        self.apiKey = apiKey
    }

    public func fetchCurrentWeather(cityName: String) async throws -> CurrentWeather {
        let request = try WeatherEndpoint.currentWeather(cityName: cityName, apiKey: apiKey).asURLRequest()
        let dto: CurrentWeatherDTO = try await httpClient.perform(request)
        return WeatherMapper.toDomain(dto)
    }

    public func fetchForecast(cityName: String) async throws -> Forecast {
        let request = try WeatherEndpoint.forecast(cityName: cityName, apiKey: apiKey).asURLRequest()
        let dto: ForecastDTO = try await httpClient.perform(request)
        return WeatherMapper.toDomain(dto)
    }
}
