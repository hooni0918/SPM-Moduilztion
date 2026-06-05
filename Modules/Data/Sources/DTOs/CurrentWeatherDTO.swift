//
//  CurrentWeatherDTO.swift
//  Data
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation

/// OpenWeatherMap `/weather` 응답 DTO.
/// JSON 구조와 동일한 형태로 정의하고, Domain 엔터티는 별도 Mapper에서 생성한다.
struct CurrentWeatherDTO: Decodable, Sendable {
    let name: String
    let main: Main
    let weather: [Weather]
    let dt: TimeInterval

    struct Main: Decodable, Sendable {
        let temp: Double
        let humidity: Int
    }

    struct Weather: Decodable, Sendable {
        let description: String
        let icon: String
    }
}
