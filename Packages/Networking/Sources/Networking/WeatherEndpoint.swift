//
//  WeatherEndpoint.swift
//  Networking
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation
import Core

/// OpenWeatherMap API 엔드포인트 정의.
/// Builder 패턴으로 URLRequest를 선언적으로 구성한다.
public enum WeatherEndpoint {
    private static let baseURL = "https://api.openweathermap.org/data/2.5"

    /// 현재 날씨 엔드포인트.
    case currentWeather(cityName: String, apiKey: String)
    /// 5일 예보 엔드포인트.
    case forecast(cityName: String, apiKey: String)

    public func asURLRequest() throws -> URLRequest {
        var components = URLComponents(string: WeatherEndpoint.baseURL + path)
        components?.queryItems = queryItems
        guard let url = components?.url else {
            throw WeatherError.networkFailure(statusCode: -1)
        }
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        return request
    }

    private var path: String {
        switch self {
        case .currentWeather: return "/weather"
        case .forecast:       return "/forecast"
        }
    }

    private var queryItems: [URLQueryItem] {
        switch self {
        case .currentWeather(let city, let key):
            return [
                URLQueryItem(name: "q", value: city),
                URLQueryItem(name: "appid", value: key),
                URLQueryItem(name: "units", value: "metric"),
                URLQueryItem(name: "lang", value: "kr"),
            ]
        case .forecast(let city, let key):
            return [
                URLQueryItem(name: "q", value: city),
                URLQueryItem(name: "appid", value: key),
                URLQueryItem(name: "units", value: "metric"),
                URLQueryItem(name: "lang", value: "kr"),
                URLQueryItem(name: "cnt", value: "40"),
            ]
        }
    }
}
