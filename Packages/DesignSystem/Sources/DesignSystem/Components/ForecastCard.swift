//
//  ForecastCard.swift
//  DesignSystem
//
//  Created by 이지훈 on 5/27/26.
//

import SwiftUI
import Core

/// 5일 예보의 단일 카드 컴포넌트.
public struct ForecastCard: View {
    private let date: Date
    private let iconCode: String
    private let temperatureCelsius: Double
    private let description: String

    public init(
        date: Date,
        iconCode: String,
        temperatureCelsius: Double,
        description: String
    ) {
        self.date = date
        self.iconCode = iconCode
        self.temperatureCelsius = temperatureCelsius
        self.description = description
    }

    public var body: some View {
        VStack(spacing: 8) {
            Text(date.forecastLabel())
                .font(WeatherTypography.forecastDate)
                .foregroundStyle(WeatherColors.fallbackSecondary)

            WeatherIconView(iconCode: iconCode, size: 36)

            Text("\(Int(temperatureCelsius.rounded()))°")
                .font(WeatherTypography.forecastTemp)
                .foregroundStyle(WeatherColors.fallbackPrimary)

            Text(description)
                .font(WeatherTypography.caption)
                .foregroundStyle(WeatherColors.fallbackSecondary)
                .lineLimit(1)
        }
        .padding(12)
        .background(WeatherColors.fallbackCard)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
