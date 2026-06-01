//
//  WeatherViewModel.swift
//  FeatureWeather
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation
import Observation
import Domain

/// 현재 날씨 + 5일 예보를 관리하는 ViewModel.
/// `@Observable` + `@MainActor`로 Swift 6 strict concurrency를 준수한다.
@MainActor
@Observable
public final class WeatherViewModel {

    // MARK: - State

    /// 현재 날씨 데이터.
    public var currentWeather: CurrentWeather?

    /// 5일 예보 데이터.
    public var forecast: Forecast?

    /// 로딩 상태.
    public var isLoading: Bool = false

    /// 에러 메시지.
    public var errorMessage: String?

    /// 현재 표시 중인 도시명.
    public private(set) var cityName: String

    // MARK: - Dependencies

    private let fetchCurrentWeather: FetchCurrentWeatherUseCase
    private let fetchForecast: FetchForecastUseCase

    public init(
        cityName: String,
        fetchCurrentWeather: FetchCurrentWeatherUseCase,
        fetchForecast: FetchForecastUseCase
    ) {
        self.cityName = cityName
        self.fetchCurrentWeather = fetchCurrentWeather
        self.fetchForecast = fetchForecast
    }

    // MARK: - Actions

    /// 현재 도시의 날씨와 예보를 동시에 불러온다.
    public func loadWeather() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        await withTaskGroup(of: Void.self) { group in
            group.addTask { [weak self] in
                guard let self else { return }
                do {
                    let weather = try await self.fetchCurrentWeather.execute(cityName: self.cityName)
                    await MainActor.run { self.currentWeather = weather }
                } catch let error as DomainError {
                    await MainActor.run { self.errorMessage = error.errorDescription }
                } catch {
                    await MainActor.run {
                        self.errorMessage = DomainError.weatherUnavailable(reason: error.localizedDescription).errorDescription
                    }
                }
            }

            group.addTask { [weak self] in
                guard let self else { return }
                do {
                    let fc = try await self.fetchForecast.execute(cityName: self.cityName)
                    await MainActor.run { self.forecast = fc }
                } catch {
                    // 예보 실패는 현재 날씨와 독립적으로 처리
                }
            }
        }
    }

    /// 다른 도시로 전환한다.
    public func switchCity(to name: String) async {
        cityName = name
        currentWeather = nil
        forecast = nil
        await loadWeather()
    }
}
