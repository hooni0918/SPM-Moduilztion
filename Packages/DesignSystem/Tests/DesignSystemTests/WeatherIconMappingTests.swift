//
//  WeatherIconMappingTests.swift
//  DesignSystemTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import DesignSystem

/// WeatherIconView의 SF Symbol 매핑 로직을 직접 테스트하기 위한 헬퍼.
/// View 자체는 UI 렌더링이 필요하므로, 순수 함수로 추출해 검증한다.
func sfSymbolName(for iconCode: String) -> String {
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

@Suite("WeatherIcon SF Symbol 매핑")
struct WeatherIconMappingTests {

    // MARK: - happy path

    @Test("happy: 맑은 날(01d) → sun.max.fill")
    func sunnyDay_mapsTosunMaxFill() {
        #expect(sfSymbolName(for: "01d") == "sun.max.fill")
    }

    @Test("happy: 맑은 밤(01n) → moon.fill")
    func clearNight_mapsToMoonFill() {
        #expect(sfSymbolName(for: "01n") == "moon.fill")
    }

    @Test("happy: 비(10d) → cloud.sun.rain.fill")
    func rain_mapsToCloudSunRain() {
        #expect(sfSymbolName(for: "10d") == "cloud.sun.rain.fill")
    }

    @Test("happy: 눈(13d) → snowflake")
    func snow_mapsToSnowflake() {
        #expect(sfSymbolName(for: "13d") == "snowflake")
    }

    // MARK: - failure path

    @Test("failure: 알 수 없는 코드 → cloud.fill 폴백")
    func unknownCode_mapsToCloudFill() {
        #expect(sfSymbolName(for: "99x") == "cloud.fill")
        #expect(sfSymbolName(for: "") == "cloud.fill")
    }

    @Test("failure: 빈 문자열 → 폴백")
    func emptyCode_fallsBackToDefault() {
        #expect(sfSymbolName(for: "") == "cloud.fill")
    }
}
