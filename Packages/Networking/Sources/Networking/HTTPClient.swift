//
//  HTTPClient.swift
//  Networking
//
//  Created by 이지훈 on 5/27/26.
//

import Foundation
import Core

/// HTTP 요청 실행 추상화 프로토콜.
/// Data 모듈의 Repository가 이 프로토콜을 통해 네트워크 요청을 수행한다.
public protocol HTTPClient: Sendable {
    /// 주어진 URLRequest를 실행하고 디코딩된 결과를 반환한다.
    func perform<T: Decodable & Sendable>(_ request: URLRequest) async throws -> T
}

/// URLSession 기반 HTTPClient 구현체.
public final class URLSessionHTTPClient: HTTPClient {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func perform<T: Decodable & Sendable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw WeatherError.networkFailure(statusCode: -1)
        }

        switch httpResponse.statusCode {
        case 200...299:
            break
        case 401, 403:
            // OpenWeatherMap은 키가 없거나/유효하지 않거나/아직 활성화 전이면 401을 반환한다.
            throw WeatherError.invalidAPIKey
        case 404:
            throw WeatherError.cityNotFound
        default:
            throw WeatherError.networkFailure(statusCode: httpResponse.statusCode)
        }

        do {
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .useDefaultKeys
            return try decoder.decode(T.self, from: data)
        } catch {
            throw WeatherError.decodingFailure
        }
    }
}
