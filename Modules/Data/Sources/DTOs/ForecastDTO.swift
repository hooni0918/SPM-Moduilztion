//
//  ForecastDTO.swift
//  Data
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation

/// OpenWeatherMap `/forecast` 응답 DTO.
struct ForecastDTO: Decodable, Sendable {
    let city: City
    let list: [ForecastItemDTO]

    struct City: Decodable, Sendable {
        let name: String
    }
}

struct ForecastItemDTO: Decodable, Sendable {
    let dt: TimeInterval
    let main: Main
    let weather: [Weather]

    struct Main: Decodable, Sendable {
        let temp: Double
    }

    struct Weather: Decodable, Sendable {
        let description: String
        let icon: String
    }
}
