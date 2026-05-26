import Foundation
import Core

/// HTTP 요청을 처리하는 클라이언트 프로토콜
/// 테스트 시 Mock 구현체로 교체 가능하도록 프로토콜로 추상화
public protocol HTTPClientProtocol: Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}

/// URLSession 기반 HTTP 클라이언트 구현체
public struct HTTPClient: HTTPClientProtocol, Sendable {
    private let session: URLSession

    public init(session: URLSession = .shared) {
        self.session = session
    }

    public func data(for request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: request)
        } catch {
            throw AppError.networkFailure(error.localizedDescription)
        }
    }
}
