import Domain

// MARK: - SearchViewModelRepresentable 프로토콜

/// SearchViewModel이 채택하는 표현 프로토콜
///
/// 이 프로토콜을 정의함으로써 두 가지 이점을 얻습니다:
/// 1. 테스트 더블(스텁) 작성 시 이 프로토콜만 채택하면 됩니다.
/// 2. FeatureSearch를 사용하는 상위 모듈이 SearchViewModel의 구체 타입에 의존하지 않아도 됩니다.
///
/// - Note: `@MainActor`를 붙여 UI 관련 상태가 항상 메인 스레드에서 접근됨을 보장합니다.
@MainActor
public protocol SearchViewModelRepresentable: AnyObject {
    /// 현재 검색 결과 도시 목록
    ///
    /// 검색이 완료된 경우 도시 배열을 반환하고,
    /// 검색 전/로딩 중/오류 상태에서는 빈 배열을 반환합니다.
    var results: [City] { get }

    /// 현재 검색어
    var searchQuery: String { get }

    /// 로딩 여부
    var isLoading: Bool { get }

    /// 오류 메시지 (없으면 nil)
    var errorMessage: String? { get }
}
