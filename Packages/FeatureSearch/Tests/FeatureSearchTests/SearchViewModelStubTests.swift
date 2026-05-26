import XCTest
@testable import FeatureSearch
import Domain

// MARK: - SearchViewModelStub (테스트 더블)

/// SearchViewModelRepresentable 프로토콜을 채택하는 테스트 더블(스텁)
///
/// 사전에 주입된 도시 배열을 `results`로 노출합니다.
/// 실제 네트워크/UseCase 없이 SearchViewModel과 동일한 인터페이스를 제공합니다.
///
/// - 사용 예:
/// ```swift
/// let stub = SearchViewModelStub(cities: [City(name: "Seoul", ...)])
/// XCTAssertEqual(stub.results.first?.name, "Seoul")
/// ```
@MainActor
final class SearchViewModelStub: SearchViewModelRepresentable {
    /// 초기화 시 주입된 도시 배열을 그대로 반환
    let results: [City]

    /// 스텁의 검색어는 항상 빈 문자열 (검색 동작 없음)
    let searchQuery: String = ""

    /// 스텁은 항상 로딩 중이 아님
    let isLoading: Bool = false

    /// 스텁은 항상 오류 없음
    let errorMessage: String? = nil

    /// - Parameter cities: 스텁이 반환할 사전 시드(pre-seeded) 도시 배열
    init(cities: [City]) {
        self.results = cities
    }
}

// MARK: - XCTest: SearchViewModelStub 단위 테스트

/// Sub-AC 1 검증:
/// SearchViewModelStub이 사전 시드된 배열로 초기화될 때
/// `results.first?.name == "Seoul"` 이고 `results.count == 1` 임을 검증합니다.
final class SearchViewModelStubTests: XCTestCase {

    // MARK: - 해피패스: 서울 도시가 정확히 1개 포함되어야 함

    /// Sub-AC 1 해피패스:
    /// `[City(name: "Seoul", ...)]`로 초기화된 스텁의 `results.first?.name`이 "Seoul"이고
    /// `results.count`가 1이어야 합니다.
    @MainActor
    func test_stub_results_containsSeoul_whenInitialisedWithSeoulCity() {
        // Given: 서울 도시 1개로 초기화된 스텁
        let seoulCity = City(name: "Seoul", country: "KR", latitude: 37.5665, longitude: 126.9780)
        let stub = SearchViewModelStub(cities: [seoulCity])

        // Then: results.first?.name == "Seoul"
        XCTAssertEqual(
            stub.results.first?.name,
            "Seoul",
            "첫 번째 도시 이름이 'Seoul'이어야 합니다"
        )

        // Then: results.count == 1
        XCTAssertEqual(
            stub.results.count,
            1,
            "도시 목록은 정확히 1개여야 합니다"
        )
    }

    // MARK: - 엣지 케이스: 빈 배열로 초기화하면 results가 비어야 함

    /// Sub-AC 1 엣지 케이스:
    /// 빈 배열로 초기화된 스텁의 `results`는 비어있어야 합니다.
    @MainActor
    func test_stub_results_isEmpty_whenInitialisedWithEmptyArray() {
        // Given: 빈 도시 배열로 초기화된 스텁
        let stub = SearchViewModelStub(cities: [])

        // Then: results는 비어있어야 함
        XCTAssertTrue(
            stub.results.isEmpty,
            "빈 배열로 초기화하면 results가 비어있어야 합니다"
        )
        XCTAssertEqual(stub.results.count, 0)
    }
}
