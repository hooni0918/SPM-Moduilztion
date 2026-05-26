import Domain

/// SearchRepository 프로토콜의 Data 레이어 구현체
/// CityDataSource를 통해 DTO를 가져오고, CityMapper로 Domain 엔티티로 변환합니다.
/// 데이터 소스 주입(의존성 역전)을 통해 테스트 시 Mock으로 교체 가능합니다.
public final class SearchRepositoryImpl: SearchRepository {
    private let dataSource: any CityDataSource
    private let mapper = CityMapper()

    /// - Parameter dataSource: 도시 검색 데이터 소스
    ///   (프로덕션: RemoteCityDataSource / 테스트: MockCityDataSource)
    public init(dataSource: any CityDataSource) {
        self.dataSource = dataSource
    }

    /// 도시 검색 — 실제 네트워크 호출 없이 데이터 소스에 위임
    public func search(query: String) async throws -> [Domain.City] {
        let dto = try await dataSource.fetchCities(query: query)
        return mapper.map(dto)
    }
}
