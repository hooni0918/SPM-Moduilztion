//
//  NetworkError.swift
//  Networking
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation

/// 네트워크 계층의 인프라 에러.
///
/// 이 타입은 HTTP/디코딩 같은 **인프라 세부사항**만 표현한다.
/// 도메인은 이 타입을 알지 못하며, Data 계층이 `DomainError`로 번역(anti-corruption)한다.
public enum NetworkError: Error, Equatable, Sendable {
    /// URL을 구성할 수 없을 때.
    case invalidURL
    /// HTTPURLResponse로 캐스팅할 수 없는 비정상 응답.
    case unexpectedResponse
    /// 인증 실패 (HTTP 401/403). 키 없음·무효·미활성 포함.
    case unauthorized
    /// 리소스를 찾을 수 없음 (HTTP 404).
    case notFound
    /// 그 외 서버 응답 실패 (상태 코드 포함).
    case server(statusCode: Int)
    /// 응답 본문 디코딩 실패.
    case decodingFailed
    /// 앱 환경에서 API 키를 찾을 수 없음.
    case missingAPIKey
}
