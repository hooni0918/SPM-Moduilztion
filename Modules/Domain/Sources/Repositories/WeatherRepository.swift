//
//  WeatherRepository.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

/// 날씨 데이터 접근을 추상화하는 Repository 프로토콜.
/// Domain은 이 프로토콜만 알고, 구체 구현(Data 모듈)은 알지 못한다.
/// 파라미터로 원시 String이 아닌 `CityName` Value Object를 받아 도메인 언어로 말한다.
public protocol WeatherRepository: Sendable {
    /// 특정 도시의 현재 날씨를 가져온다.
    func fetchCurrentWeather(city: CityName) async throws -> CurrentWeather
    /// 특정 도시의 5일 예보를 가져온다.
    func fetchForecast(city: CityName) async throws -> Forecast
}
