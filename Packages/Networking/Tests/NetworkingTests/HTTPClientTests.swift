import Testing
@testable import Networking
import Foundation
import Core

// MARK: - Stub HTTPClient for testing patterns

/// 사전 정의된 결과를 반환하는 StubHTTPClient.
/// URLProtocol 레이어를 우회해 Swift 6 concurrency 환경에서 안정적으로 동작한다.
final class StubHTTPClient: HTTPClient, @unchecked Sendable {
    private let errorToThrow: WeatherError?

    init(throwing error: WeatherError? = nil) {
        self.errorToThrow = error
    }

    func perform<T: Decodable & Sendable>(_ request: URLRequest) async throws -> T {
        if let error = errorToThrow {
            throw error
        }
        // 기본 응답: MockResponse를 JSON으로 인코딩 후 디코딩
        let json = #"{"status":"ok"}"#
        guard let data = json.data(using: .utf8),
              let result = try? JSONDecoder().decode(T.self, from: data) else {
            throw WeatherError.decodingFailure
        }
        return result
    }
}

struct MockResponse: Decodable, Sendable {
    let status: String
}

@Suite("WeatherEndpoint + HTTPClient 통합")
struct HTTPClientTests {

    // MARK: - happy path

    @Test("happy: StubClient가 정의된 응답을 반환")
    func stubClient_returnsDefinedResponse() async throws {
        let client = StubHTTPClient()
        let request = URLRequest(url: URL(string: "https://example.com")!)
        let result: MockResponse = try await client.perform(request)
        #expect(result.status == "ok")
    }

    @Test("happy: EndPoint URL에 apiKey 포함 확인")
    func endpoint_containsAPIKey() throws {
        let key = "secret_key_123"
        let request = try WeatherEndpoint.currentWeather(cityName: "Seoul", apiKey: key).asURLRequest()
        #expect(request.url?.absoluteString.contains(key) == true)
    }

    // MARK: - failure path

    @Test("failure: cityNotFound 에러 전파")
    func stubClient_throwsCityNotFound_propagates() async throws {
        let client = StubHTTPClient(throwing: .cityNotFound)
        let request = URLRequest(url: URL(string: "https://example.com")!)
        await #expect(throws: WeatherError.cityNotFound) {
            let _: MockResponse = try await client.perform(request)
        }
    }

    @Test("failure: networkFailure 에러 전파")
    func stubClient_throwsNetworkFailure_propagates() async throws {
        let client = StubHTTPClient(throwing: .networkFailure(statusCode: 500))
        let request = URLRequest(url: URL(string: "https://example.com")!)
        await #expect(throws: WeatherError.networkFailure(statusCode: 500)) {
            let _: MockResponse = try await client.perform(request)
        }
    }

    @Test("failure: decodingFailure 에러 전파")
    func stubClient_throwsDecodingFailure_propagates() async throws {
        let client = StubHTTPClient(throwing: .decodingFailure)
        let request = URLRequest(url: URL(string: "https://example.com")!)
        await #expect(throws: WeatherError.decodingFailure) {
            let _: MockResponse = try await client.perform(request)
        }
    }
}
