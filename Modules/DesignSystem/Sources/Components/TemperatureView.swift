//
//  TemperatureView.swift
//  DesignSystem
//
//  Created by 이지훈 on 5/27/26.
//

import SwiftUI

/// 섭씨 온도를 대형 텍스트로 표시하는 컴포넌트.
public struct TemperatureView: View {
    private let celsius: Double

    public init(celsius: Double) {
        self.celsius = celsius
    }

    public var body: some View {
        Text(formattedTemperature)
            .font(WeatherTypography.temperature)
            .foregroundStyle(WeatherColors.fallbackPrimary)
    }

    private var formattedTemperature: String {
        let rounded = Int(celsius.rounded())
        return "\(rounded)°"
    }
}

#Preview {
    TemperatureView(celsius: 22.5)
        .padding()
        .background(WeatherColors.fallbackBackground)
}
