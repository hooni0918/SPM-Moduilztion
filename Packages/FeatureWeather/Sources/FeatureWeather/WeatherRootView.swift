//
//  WeatherRootView.swift
//  FeatureWeather
//
//  Created by 이지훈 on 5/27/26.
//

import SwiftUI
import Core
import DesignSystem

/// 날씨 루트 뷰: 현재 날씨 + 5일 예보를 하나의 스크롤 뷰에 표시한다.
public struct WeatherRootView: View {
    @Bindable private var viewModel: WeatherViewModel

    public init(viewModel: WeatherViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        ZStack {
            backgroundGradient
                .ignoresSafeArea()

            if viewModel.isLoading {
                ProgressView("날씨 불러오는 중...")
                    .foregroundStyle(.white)
            } else if let error = viewModel.errorMessage {
                ErrorView(message: error) {
                    Task { await viewModel.loadWeather() }
                }
            } else {
                ScrollView {
                    VStack(spacing: 24) {
                        currentWeatherSection
                        forecastSection
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 60)
                }
            }
        }
        .task { await viewModel.loadWeather() }
    }

    // MARK: - Sections

    @ViewBuilder
    private var currentWeatherSection: some View {
        if let weather = viewModel.currentWeather {
            VStack(spacing: 8) {
                Text(weather.city.value)
                    .font(WeatherTypography.cityName)
                    .foregroundStyle(WeatherColors.primary)

                WeatherIconView(iconCode: weather.condition.iconCode, size: 80)

                TemperatureView(celsius: weather.temperature.celsius)

                Text(weather.condition.description)
                    .font(WeatherTypography.description)
                    .foregroundStyle(WeatherColors.secondary)

                HStack(spacing: 16) {
                    Label(weather.humidity.display, systemImage: "humidity.fill")
                    Text("측정: \(DateFormatter.currentWeatherFull.string(from: weather.measuredAt))")
                }
                .font(WeatherTypography.caption)
                .foregroundStyle(WeatherColors.secondary)
            }
        }
    }

    @ViewBuilder
    private var forecastSection: some View {
        if let forecast = viewModel.forecast, !forecast.items.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("5일 예보")
                    .font(.headline)
                    .foregroundStyle(WeatherColors.secondary)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(Array(forecast.items.enumerated()), id: \.offset) { _, item in
                            ForecastCard(
                                date: item.date,
                                iconCode: item.condition.iconCode,
                                temperatureCelsius: item.temperature.celsius,
                                description: item.condition.description
                            )
                        }
                    }
                }
            }
        }
    }

    private var backgroundGradient: some View {
        LinearGradient(
            colors: [
                Color(red: 0.1, green: 0.4, blue: 0.9),
                Color(red: 0.05, green: 0.2, blue: 0.6),
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
