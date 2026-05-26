import Foundation

/// 앱 전역에서 사용하는 에러 타입
/// Clean Architecture에서 각 레이어의 에러를 하나의 타입으로 통합합니다.
public enum AppError: Error, Sendable, Equatable {
    /// 네트워크 연결 실패
    case networkFailure(String)
    /// API 키가 없거나 잘못됨
    case apiKeyMissing
    /// JSON 파싱 실패
    case parsingError(String)
    /// 알 수 없는 에러
    case unknown(String)
}

extension AppError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .networkFailure(let message):
            return "네트워크 오류: \(message)"
        case .apiKeyMissing:
            return "API 키가 설정되지 않았습니다. Secrets.xcconfig를 확인하세요."
        case .parsingError(let message):
            return "데이터 파싱 오류: \(message)"
        case .unknown(let message):
            return "알 수 없는 오류: \(message)"
        }
    }
}
