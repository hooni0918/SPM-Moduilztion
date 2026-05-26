import Testing
@testable import Data
import Domain

// MARK: - Mock

/// 테스트 전용 Mock CityDataSource
/// 사전에 구성된 스텁 DTO를 반환하며 실제 네트워크 호출을 하지 않음
struct MockCityDataSource: CityDataSource {
    let stubResponse: CityResponseDTO

    func fetchCities(query: String) async throws -> CityResponseDTO {
        return stubResponse
    }
}

// MARK: - Tests

/// SearchRepositoryImpl 단위 테스트
/// Sub-AC 3: Mock 데이터 소스를 사용한 도시 검색 Repository 테스트
@Suite("SearchRepositoryImpl 테스트")
struct SearchRepositoryImplTests {

    /// 해피패스: Mock 데이터 소스가 Seoul 스텁 DTO를 반환할 때
    /// - search(query:)가 비어있지 않은 배열을 반환해야 함
    /// - 첫 번째 결과의 name이 "Seoul"이어야 함
    /// - 실제 네트워크 호출이 발생하지 않음
    @Test("Mock 데이터 소스를 통해 Seoul이 첫 번째 결과로 반환되어야 함")
    func searchReturnsCitiesWithSeoulFirst() async throws {
        // Given: Seoul을 포함한 스텁 DTO를 반환하는 Mock 데이터 소스
        let stubDTO: CityResponseDTO = [
            CityItemDTO(
                name: "Seoul",
                lat: 37.5665,
                lon: 126.9780,
                country: "KR",
                state: "Seoul"
            ),
            CityItemDTO(
                name: "Seongnam",
                lat: 37.4449,
                lon: 127.1388,
                country: "KR"
            )
        ]
        let mockDataSource = MockCityDataSource(stubResponse: stubDTO)
        let repository = SearchRepositoryImpl(dataSource: mockDataSource)

        // When: "Seoul" 쿼리로 도시 검색
        let results = try await repository.search(query: "Seoul")

        // Then: 결과가 비어있지 않고 첫 번째 도시명이 "Seoul"이어야 함
        #expect(results.count > 0, "검색 결과가 비어있지 않아야 합니다")
        #expect(results.first?.name == "Seoul", "첫 번째 결과의 도시명이 'Seoul'이어야 합니다")
    }

    /// 엣지 케이스: Mock 데이터 소스가 빈 배열을 반환할 때
    /// search(query:)도 빈 배열을 반환해야 함
    @Test("데이터 소스가 빈 응답을 반환하면 빈 배열이 반환되어야 함")
    func searchReturnsEmptyArrayWhenDataSourceReturnsEmpty() async throws {
        // Given: 빈 배열을 반환하는 Mock 데이터 소스
        let mockDataSource = MockCityDataSource(stubResponse: [])
        let repository = SearchRepositoryImpl(dataSource: mockDataSource)

        // When: 임의의 쿼리로 검색
        let results = try await repository.search(query: "UnknownCity")

        // Then: 결과가 빈 배열이어야 함
        #expect(results.isEmpty, "데이터 소스가 빈 응답을 반환하면 결과도 비어있어야 합니다")
    }
}
