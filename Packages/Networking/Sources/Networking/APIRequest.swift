import Foundation
import Core

/// API 요청을 표현하는 값 타입
public struct APIRequest: Sendable {
    public let baseURL: String
    public let path: String
    public let queryItems: [URLQueryItem]
    public let apiKey: String

    public init(baseURL: String, path: String, queryItems: [URLQueryItem], apiKey: String) {
        self.baseURL = baseURL
        self.path = path
        self.queryItems = queryItems
        self.apiKey = apiKey
    }

    /// URLRequest로 변환
    /// API 키는 쿼리 파라미터로 전달 (OpenWeatherMap Free Tier 방식)
    public func toURLRequest() throws -> URLRequest {
        guard !apiKey.isEmpty else {
            throw AppError.apiKeyMissing
        }

        var components = URLComponents(string: baseURL + path)
        var allQueryItems = queryItems
        allQueryItems.append(URLQueryItem(name: "appid", value: apiKey))
        components?.queryItems = allQueryItems

        guard let url = components?.url else {
            throw AppError.networkFailure("유효하지 않은 URL")
        }

        return URLRequest(url: url)
    }
}
