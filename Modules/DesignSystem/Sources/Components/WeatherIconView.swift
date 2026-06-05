//
//  WeatherIconView.swift
//  DesignSystem
//
//  Created by 이지훈 on 5/27/26.
//

import SwiftUI

/// OpenWeatherMap 아이콘 코드를 SF Symbol 매핑하여 표시하는 컴포넌트.
public struct WeatherIconView: View {
    private let iconCode: String
    private let size: CGFloat

    public init(iconCode: String, size: CGFloat = 60) {
        self.iconCode = iconCode
        self.size = size
    }

    public var body: some View {
        Image(systemName: sfSymbolName)
            .renderingMode(.original)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
    }

    private var sfSymbolName: String {
        switch iconCode {
        case "01d": return "sun.max.fill"
        case "01n": return "moon.fill"
        case "02d", "02n": return "cloud.sun.fill"
        case "03d", "03n": return "cloud.fill"
        case "04d", "04n": return "smoke.fill"
        case "09d", "09n": return "cloud.rain.fill"
        case "10d": return "cloud.sun.rain.fill"
        case "10n": return "cloud.moon.rain.fill"
        case "11d", "11n": return "cloud.bolt.fill"
        case "13d", "13n": return "snowflake"
        case "50d", "50n": return "cloud.fog.fill"
        default: return "cloud.fill"
        }
    }
}
