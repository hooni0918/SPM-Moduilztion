//
//  Temperature.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

/// 온도 Value Object.
///
/// 섭씨를 단일 진실의 원천으로 저장하고, 변환·표시 로직을 한곳에 모은다.
/// 화씨 변환·반올림·표시 포맷이 여러 View에 중복되지 않는다.
public struct Temperature: Equatable, Sendable {
    /// 섭씨 온도.
    public let celsius: Double

    public init(celsius: Double) {
        self.celsius = celsius
    }

    /// 화씨 변환값.
    public var fahrenheit: Double {
        celsius * 9 / 5 + 32
    }

    /// 표시용으로 반올림한 정수 섭씨값.
    public var roundedCelsius: Int {
        Int(celsius.rounded())
    }

    /// 표시용 문자열 (e.g. "22°").
    public var displayCelsius: String {
        "\(roundedCelsius)°"
    }
}
