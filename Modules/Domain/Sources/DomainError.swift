//
//  DomainError.swift
//  Domain
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation

/// 도메인 계층이 정의하는 에러.
///
/// 비즈니스 어휘(ubiquitous language)로만 표현하며, HTTP 상태코드·JSON 디코딩 같은
/// 인프라 세부사항은 담지 않는다. 인프라 에러(`NetworkError`)는 Data 계층이 이 타입으로 번역한다.
public enum DomainError: Error, Equatable, Sendable {
    /// 도시명이 도메인 규칙(공백 제외 2자 이상)을 만족하지 못함.
    case invalidCityName
    /// 습도가 유효 범위(0~100%)를 벗어남.
    case invalidHumidity(Int)
    /// 도시를 찾을 수 없음.
    case cityNotFound
    /// 날씨를 가져올 수 없음. `reason`은 사용자에게 보여줄 메시지(인프라 세부사항은 은닉).
    case weatherUnavailable(reason: String)
}

extension DomainError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .invalidCityName:
            return "도시명은 공백을 제외하고 2자 이상이어야 합니다."
        case .invalidHumidity(let value):
            return "습도 값이 올바르지 않습니다 (\(value)). 0~100 범위여야 합니다."
        case .cityNotFound:
            return "도시를 찾을 수 없습니다. 도시명을 확인해 주세요."
        case .weatherUnavailable(let reason):
            return reason
        }
    }
}
