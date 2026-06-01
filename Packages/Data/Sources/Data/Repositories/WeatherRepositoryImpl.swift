//
//  WeatherRepositoryImpl.swift
//  Data
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation
import Domain
import Networking

/// `WeatherRepository` 프로토콜의 구체 구현체.
/// HTTPClient를 통해 네트워크 요청을 수행하고 DTO를 Domain 엔터티로 변환한다.
///
/// 인프라 에러(`NetworkError`)를 도메인 에러(`DomainError`)로 번역하는 anti-corruption 경계이기도 하다.
/// 덕분에 Domain 계층은 HTTP 상태코드·JSON 디코딩 같은 세부사항을 전혀 모른다.
public final class WeatherRepositoryImpl: WeatherRepository {
    private let httpClient: any HTTPClient
    private let apiKey: String

    public init(httpClient: some HTTPClient, apiKey: String) {
        self.httpClient = httpClient
        self.apiKey = apiKey
    }

    public func fetchCurrentWeather(city: CityName) async throws -> CurrentWeather {
        do {
            let request = try WeatherEndpoint.currentWeather(cityName: city.value, apiKey: apiKey).asURLRequest()
            let dto: CurrentWeatherDTO = try await httpClient.perform(request)
            return try WeatherMapper.toDomain(dto)
        } catch let error as NetworkError {
            throw Self.mapToDomain(error)
        }
    }

    public func fetchForecast(city: CityName) async throws -> Forecast {
        do {
            let request = try WeatherEndpoint.forecast(cityName: city.value, apiKey: apiKey).asURLRequest()
            let dto: ForecastDTO = try await httpClient.perform(request)
            return try WeatherMapper.toDomain(dto)
        } catch let error as NetworkError {
            throw Self.mapToDomain(error)
        }
    }

    /// 인프라 에러를 도메인 어휘로 번역한다. HTTP/디코딩 세부사항은 reason 문자열에만 남기고 타입에서는 숨긴다.
    private static func mapToDomain(_ error: NetworkError) -> DomainError {
        switch error {
        case .notFound:
            return .cityNotFound
        case .unauthorized:
            return .weatherUnavailable(reason: "API 키가 유효하지 않거나 아직 활성화되지 않았습니다. 키를 확인해 주세요(새 키는 활성화까지 최대 2시간 소요).")
        case .missingAPIKey:
            return .weatherUnavailable(reason: "API 키가 설정되지 않았습니다. Secrets.xcconfig에 OPENWEATHER_API_KEY를 입력하세요.")
        case .decodingFailed:
            return .weatherUnavailable(reason: "데이터 형식이 올바르지 않습니다.")
        case .server(let statusCode):
            return .weatherUnavailable(reason: "서버 오류가 발생했습니다 (코드: \(statusCode)).")
        case .unexpectedResponse, .invalidURL:
            return .weatherUnavailable(reason: "네트워크 응답을 처리할 수 없습니다.")
        }
    }
}
