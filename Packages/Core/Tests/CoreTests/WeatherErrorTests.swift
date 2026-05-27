//
//  WeatherErrorTests.swift
//  CoreTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import Core

@Suite("WeatherError")
struct WeatherErrorTests {

    // MARK: - happy path

    @Test("cityNotFound: 로컬라이즈된 메시지 포함")
    func cityNotFound_hasLocalizedMessage() {
        let error = WeatherError.cityNotFound
        #expect(error.errorDescription?.isEmpty == false)
        #expect(error.errorDescription?.contains("도시") == true)
    }

    @Test("networkFailure: 상태 코드 포함")
    func networkFailure_containsStatusCode() {
        let error = WeatherError.networkFailure(statusCode: 404)
        #expect(error.errorDescription?.contains("404") == true)
    }

    // MARK: - failure / equality

    @Test("동일 케이스는 동등")
    func equalCasesAreEqual() {
        #expect(WeatherError.cityNotFound == WeatherError.cityNotFound)
        #expect(WeatherError.decodingFailure == WeatherError.decodingFailure)
    }

    @Test("다른 케이스는 비동등")
    func differentCasesAreNotEqual() {
        #expect(WeatherError.cityNotFound != WeatherError.decodingFailure)
    }
}
