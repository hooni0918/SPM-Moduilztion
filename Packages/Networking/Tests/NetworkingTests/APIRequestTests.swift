import Testing
@testable import Networking
import Core
import Foundation

/// APIRequest 테스트
@Suite("APIRequest 테스트")
struct APIRequestTests {

    /// 해피패스: 유효한 API 키와 경로로 URLRequest가 올바르게 생성되는지 확인
    @Test("유효한 파라미터로 URLRequest가 생성되어야 함")
    func validRequestCreatesURLRequest() throws {
        let request = APIRequest(
            baseURL: "https://api.openweathermap.org",
            path: "/geo/1.0/direct",
            queryItems: [URLQueryItem(name: "q", value: "Seoul"), URLQueryItem(name: "limit", value: "5")],
            apiKey: "test-api-key-123"
        )

        let urlRequest = try request.toURLRequest()
        let url = try #require(urlRequest.url)
        #expect(url.absoluteString.contains("q=Seoul"))
        #expect(url.absoluteString.contains("appid=test-api-key-123"))
    }

    /// 엣지 케이스: API 키가 빈 문자열이면 apiKeyMissing 에러가 던져지는지 확인
    @Test("빈 API 키로 요청 생성 시 apiKeyMissing 에러가 발생해야 함")
    func emptyAPIKeyThrowsApiKeyMissingError() {
        let request = APIRequest(
            baseURL: "https://api.openweathermap.org",
            path: "/geo/1.0/direct",
            queryItems: [],
            apiKey: ""
        )

        #expect(throws: AppError.apiKeyMissing) {
            _ = try request.toURLRequest()
        }
    }
}
