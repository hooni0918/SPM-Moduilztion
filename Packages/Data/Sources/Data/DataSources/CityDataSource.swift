/// 도시 검색 데이터 소스 프로토콜
/// 실제 네트워크 호출(RemoteCityDataSource) 또는
/// 테스트용 Mock(MockCityDataSource)으로 교체 가능하도록 추상화
public protocol CityDataSource: Sendable {
    /// 쿼리에 해당하는 도시 목록을 DTO 배열로 반환
    /// - Parameter query: 검색할 도시명
    /// - Returns: CityResponseDTO (= [CityItemDTO])
    func fetchCities(query: String) async throws -> CityResponseDTO
}
