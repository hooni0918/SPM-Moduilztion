import Foundation
import SwiftUI
import Core
import Domain

/// 날씨 상세 화면의 ViewModel
@MainActor
@Observable
public final class WeatherViewModel {
    // MARK: - State
    public enum ViewState: Sendable {
        case idle
        case loading
        case loaded(CurrentWeather, [ForecastDay])
        case error(String)
    }

    public var state: ViewState = .idle
    public let city: City

    // MARK: - Dependencies
    private let fetchWeatherUseCase: FetchWeatherUseCase

    public init(city: City, fetchWeatherUseCase: FetchWeatherUseCase) {
        self.city = city
        self.fetchWeatherUseCase = fetchWeatherUseCase
    }

    // MARK: - Actions

    /// 날씨 데이터 로드
    public func loadWeather() async {
        state = .loading

        do {
            let (weather, forecast) = try await fetchWeatherUseCase.execute(for: city)
            state = .loaded(weather, forecast)
        } catch let error as AppError {
            state = .error(error.errorDescription ?? "알 수 없는 오류")
        } catch {
            state = .error(error.localizedDescription)
        }
    }
}
