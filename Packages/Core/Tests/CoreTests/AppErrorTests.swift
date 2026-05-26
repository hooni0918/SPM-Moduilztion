import Testing
@testable import Core

/// AppError 테스트
@Suite("AppError 테스트")
struct AppErrorTests {

    /// 해피패스: networkFailure 에러 메시지가 올바르게 포맷되는지 확인
    @Test("networkFailure 에러 설명이 올바른 형식인지 확인")
    func networkFailureDescriptionIsCorrect() {
        let error = AppError.networkFailure("연결 시간 초과")
        #expect(error.errorDescription == "네트워크 오류: 연결 시간 초과")
    }

    /// 엣지 케이스: apiKeyMissing 에러 메시지가 설정 파일을 안내하는지 확인
    @Test("apiKeyMissing 에러 설명이 Secrets.xcconfig를 안내하는지 확인")
    func apiKeyMissingDescriptionMentionsConfig() {
        let error = AppError.apiKeyMissing
        let description = error.errorDescription ?? ""
        #expect(description.contains("Secrets.xcconfig"))
    }

    /// 해피패스: 동일한 에러는 Equatable이 true를 반환
    @Test("동일한 AppError 값은 equal이어야 함")
    func sameErrorsAreEqual() {
        let error1 = AppError.networkFailure("timeout")
        let error2 = AppError.networkFailure("timeout")
        #expect(error1 == error2)
    }

    /// 엣지 케이스: 다른 에러 케이스는 equal이 아님
    @Test("다른 AppError 값은 equal이 아니어야 함")
    func differentErrorsAreNotEqual() {
        let error1 = AppError.networkFailure("timeout")
        let error2 = AppError.apiKeyMissing
        #expect(error1 != error2)
    }
}
