//
//  WeatherError.swift
//  Core
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation

/// 앱 전역 도메인 에러 타입.
/// 모든 모듈이 이 타입을 공유하므로 Core에 배치한다.
public enum WeatherError: Error, Equatable, Sendable {
    /// 네트워크 요청 실패 (HTTP 에러 코드 포함).
    case networkFailure(statusCode: Int)
    /// 잘못된 도시명이거나 API에서 결과를 찾지 못했을 때.
    case cityNotFound
    /// JSON 디코딩 실패.
    case decodingFailure
    /// API 키가 설정되지 않았을 때.
    case missingAPIKey
    /// API 키가 유효하지 않거나 아직 활성화되지 않았을 때 (HTTP 401/403).
    case invalidAPIKey
    /// 알 수 없는 에러.
    case unknown(String)
}

extension WeatherError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .networkFailure(let code): return "네트워크 오류가 발생했습니다 (코드: \(code))"
        case .cityNotFound:             return "도시를 찾을 수 없습니다. 도시명을 확인해 주세요."
        case .decodingFailure:          return "데이터 형식이 올바르지 않습니다."
        case .missingAPIKey:            return "API 키가 설정되지 않았습니다. Secrets.xcconfig에 OPENWEATHER_API_KEY를 입력하세요."
        case .invalidAPIKey:            return "API 키가 유효하지 않거나 아직 활성화되지 않았습니다. 키를 확인하세요(새 키는 활성화까지 최대 2시간 소요)."
        case .unknown(let msg):         return "알 수 없는 오류: \(msg)"
        }
    }
}
