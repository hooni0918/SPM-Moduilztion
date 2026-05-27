//
//  WeatherEndpointTests.swift
//  NetworkingTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import Networking
import Foundation
import Core

@Suite("WeatherEndpoint")
struct WeatherEndpointTests {

    // MARK: - happy path

    @Test("happy: currentWeather 엔드포인트 URL 생성")
    func currentWeatherEndpoint_buildsCorrectURL() throws {
        let request = try WeatherEndpoint.currentWeather(cityName: "Seoul", apiKey: "testkey").asURLRequest()
        let urlString = request.url?.absoluteString ?? ""
        #expect(urlString.contains("weather"))
        #expect(urlString.contains("Seoul"))
        #expect(urlString.contains("testkey"))
        #expect(urlString.contains("units=metric"))
    }

    @Test("happy: forecast 엔드포인트 URL 생성")
    func forecastEndpoint_buildsCorrectURL() throws {
        let request = try WeatherEndpoint.forecast(cityName: "Tokyo", apiKey: "testkey").asURLRequest()
        let urlString = request.url?.absoluteString ?? ""
        #expect(urlString.contains("forecast"))
        #expect(urlString.contains("Tokyo"))
        #expect(urlString.contains("cnt=40"))
    }

    @Test("happy: HTTP 메서드는 GET")
    func endpoint_httpMethodIsGET() throws {
        let request = try WeatherEndpoint.currentWeather(cityName: "London", apiKey: "key").asURLRequest()
        #expect(request.httpMethod == "GET")
    }

    // MARK: - failure path

    @Test("failure: 빈 도시명은 URL에 q= 파라미터가 빈 값")
    func endpoint_emptyCityName_hasEmptyQueryParam() throws {
        let request = try WeatherEndpoint.currentWeather(cityName: "", apiKey: "key").asURLRequest()
        let urlString = request.url?.absoluteString ?? ""
        #expect(urlString.contains("q="))
    }
}
