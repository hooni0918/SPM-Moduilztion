//
//  TemperatureFormatTests.swift
//  DesignSystemTests
//
//  Created by 이지훈 on 5/27/26.
//

import Testing
@testable import DesignSystem

/// 온도 포맷 로직을 직접 테스트.
func formatTemperature(_ celsius: Double) -> String {
    let rounded = Int(celsius.rounded())
    return "\(rounded)°"
}

@Suite("온도 표시 포맷")
struct TemperatureFormatTests {

    // MARK: - happy path

    @Test("happy: 양수 온도 → 정수°")
    func positiveTemperature_formatsCorrectly() {
        #expect(formatTemperature(22.4) == "22°")
        #expect(formatTemperature(22.5) == "23°")  // 반올림
    }

    @Test("happy: 0도 → 0°")
    func zeroTemperature_formatsCorrectly() {
        #expect(formatTemperature(0.0) == "0°")
    }

    // MARK: - failure path

    @Test("failure: 음수 온도 → 음수 표시")
    func negativeTemperature_showsNegativeSign() {
        #expect(formatTemperature(-5.0) == "-5°")
        #expect(formatTemperature(-0.6) == "-1°")  // 반올림
    }

    @Test("failure: 극단값 → 표시 이상 없음")
    func extremeTemperature_formatsWithoutCrash() {
        #expect(formatTemperature(100.0) == "100°")
        #expect(formatTemperature(-50.0) == "-50°")
    }
}
