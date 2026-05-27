//
//  AppDependencies.swift
//  WeatherApp
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation
import Networking
import Data
import Domain

/// Composition Root: 앱의 모든 의존성을 한 곳에서 생성하고 보유한다.
///
/// 설계 의도:
/// - 외부 DI 프레임워크(Swinject, Needle 등)를 사용하지 않는다.
/// - 컴파일 타임에 타입이 결정되므로 런타임 오류가 없다.
/// - AppDependencies는 App 타겟에만 존재한다.
@MainActor
final class AppDependencies {
    // MARK: - Infrastructure
    let httpClient: any HTTPClient
    let apiKey: String

    // MARK: - Repository (구체 타입은 Data 모듈)
    let weatherRepository: any WeatherRepository

    // MARK: - UseCases (Domain)
    let fetchCurrentWeather: FetchCurrentWeatherUseCase
    let fetchForecast: FetchForecastUseCase

    init() {
        // API Key 주입: Secrets.xcconfig → Info.plist → ProcessInfo 순서로 조회
        let key = (try? APIKeyProvider.apiKey()) ?? "MISSING_API_KEY"

        self.httpClient = URLSessionHTTPClient()
        self.apiKey = key
        self.weatherRepository = WeatherRepositoryImpl(httpClient: httpClient, apiKey: key)
        self.fetchCurrentWeather = FetchCurrentWeatherUseCase(repository: weatherRepository)
        self.fetchForecast = FetchForecastUseCase(repository: weatherRepository)
    }
}
