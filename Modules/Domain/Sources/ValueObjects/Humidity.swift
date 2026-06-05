//
//  Humidity.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

/// 습도 Value Object.
///
/// 0~100% 불변식을 생성자에서 강제한다 — 범위를 벗어난 습도는 표현 자체가 불가능하다.
public struct Humidity: Equatable, Sendable {
    /// 습도 백분율 (0...100).
    public let percentage: Int

    /// - Throws: `DomainError.invalidHumidity` 0~100 범위를 벗어날 때.
    public init(_ percentage: Int) throws {
        guard (0...100).contains(percentage) else {
            throw DomainError.invalidHumidity(percentage)
        }
        self.percentage = percentage
    }

    /// 표시용 문자열 (e.g. "60%").
    public var display: String {
        "\(percentage)%"
    }
}
