//
//  CityName.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation

/// 도시명 Value Object.
///
/// "유효한 도시명"이라는 도메인 규칙을 생성자에 가둔다 — 한번 만들어지면 항상 유효하다.
/// 검증 로직이 String 확장이나 ViewModel·UseCase에 흩어지지 않고 이 타입 하나에 모인다.
public struct CityName: Equatable, Sendable, CustomStringConvertible {
    /// 앞뒤 공백이 제거된 정규화된 도시명.
    public let value: String

    /// - Parameter raw: 사용자 입력 등 정규화 전 원본 문자열.
    /// - Throws: `DomainError.invalidCityName` 공백 제외 2자 미만일 때.
    public init(_ raw: String) throws {
        let normalized = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        guard normalized.count >= 2 else {
            throw DomainError.invalidCityName
        }
        self.value = normalized
    }

    public var description: String { value }
}
