//
//  HTTPClientTests.swift
//  NetworkingTests
//
//  Created by 이지훈 on 5/27/26.
//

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

@Suite("WeatherEndpoint + HTTPClient 통합", .serialized)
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

    // MARK: - URLSessionHTTPClient 실제 상태코드 매핑

    /// 지정한 status code / body로 응답을 흉내내는 URLSession 기반 클라이언트를 만든다.
    private func makeStubbedClient(statusCode: Int, body: String) -> URLSessionHTTPClient {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        MockURLProtocol.stub = (statusCode: statusCode, data: Data(body.utf8))
        return URLSessionHTTPClient(session: URLSession(configuration: config))
    }

    @Test("happy: 200 응답은 디코딩되어 반환")
    func urlSessionClient_200_decodes() async throws {
        let client = makeStubbedClient(statusCode: 200, body: #"{"status":"ok"}"#)
        let request = URLRequest(url: URL(string: "https://api.openweathermap.org/data/2.5/weather")!)
        let result: MockResponse = try await client.perform(request)
        #expect(result.status == "ok")
    }

    @Test("failure: 401은 invalidAPIKey로 매핑 (네트워크 오류로 위장 금지)")
    func urlSessionClient_401_mapsToInvalidAPIKey() async throws {
        let client = makeStubbedClient(statusCode: 401, body: #"{"cod":401,"message":"Invalid API key"}"#)
        let request = URLRequest(url: URL(string: "https://api.openweathermap.org/data/2.5/weather")!)
        await #expect(throws: WeatherError.invalidAPIKey) {
            let _: MockResponse = try await client.perform(request)
        }
    }

    @Test("failure: 404는 cityNotFound로 매핑")
    func urlSessionClient_404_mapsToCityNotFound() async throws {
        let client = makeStubbedClient(statusCode: 404, body: #"{"cod":"404","message":"city not found"}"#)
        let request = URLRequest(url: URL(string: "https://api.openweathermap.org/data/2.5/weather")!)
        await #expect(throws: WeatherError.cityNotFound) {
            let _: MockResponse = try await client.perform(request)
        }
    }
}

// MARK: - URLProtocol 기반 응답 stub

final class MockURLProtocol: URLProtocol, @unchecked Sendable {
    nonisolated(unsafe) static var stub: (statusCode: Int, data: Data)?

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        if let stub = MockURLProtocol.stub {
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: stub.statusCode,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: stub.data)
        }
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
