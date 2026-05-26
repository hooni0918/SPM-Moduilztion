import Testing
@testable import Data
import Domain

/// CityMapper 단위 테스트
/// Sub-AC 2: CityResponseDTO → [City] 변환 검증
///
/// CityMapper는 순수 함수형 변환기(Pure Mapper)로,
/// 외부 의존성 없이 DTO → Domain 엔티티 배열 변환을 담당합니다.
@Suite("CityMapper 변환 테스트")
struct CityMapperTests {

    // MARK: - 해피패스

    /// 해피패스: Seoul 항목 하나를 담은 스텁 DTO를 매핑하면
    ///   - 결과 배열 count가 0보다 크고
    ///   - 첫 번째 원소의 name이 "Seoul"이어야 함
    @Test("Seoul CityItemDTO 하나를 매핑하면 count > 0 이고 name이 'Seoul'이어야 함")
    func singleSeoulDTOMapsToSeoulCity() {
        // Given: Seoul 정보가 담긴 단일 스텁 DTO
        let stubDTO: CityResponseDTO = [
            CityItemDTO(
                name: "Seoul",
                lat: 37.5665,
                lon: 126.9780,
                country: "KR",
                state: "Seoul"
            )
        ]

        // When: CityMapper로 변환
        let mapper = CityMapper()
        let cities = mapper.map(stubDTO)

        // Then: 결과 배열이 비어 있지 않고 첫 번째 원소의 name이 "Seoul"
        #expect(cities.count > 0, "변환된 도시 목록은 1개 이상이어야 합니다")
        #expect(cities[0].name == "Seoul", "첫 번째 도시의 이름이 'Seoul'이어야 합니다")
    }

    /// 해피패스 추가 검증: 매핑 결과의 좌표 및 국가 코드도 올바르게 전달되어야 함
    @Test("Seoul CityItemDTO가 위도·경도·국가 코드를 정확히 매핑해야 함")
    func singleSeoulDTOMapsCoordinatesAndCountry() {
        // Given
        let stubDTO: CityResponseDTO = [
            CityItemDTO(
                name: "Seoul",
                lat: 37.5665,
                lon: 126.9780,
                country: "KR"
            )
        ]

        // When
        let mapper = CityMapper()
        let cities = mapper.map(stubDTO)

        // Then
        #expect(cities.count > 0, "변환된 도시 목록은 1개 이상이어야 합니다")
        let seoul = cities[0]
        #expect(seoul.latitude == 37.5665, "위도가 올바르게 매핑되어야 합니다")
        #expect(seoul.longitude == 126.9780, "경도가 올바르게 매핑되어야 합니다")
        #expect(seoul.country == "KR", "국가 코드가 'KR'이어야 합니다")
    }

    // MARK: - 엣지 케이스

    /// 엣지 케이스: 빈 DTO 배열을 매핑하면 빈 [City] 배열이 반환되어야 함
    @Test("빈 CityResponseDTO를 매핑하면 빈 배열이 반환되어야 함")
    func emptyDTOArrayMapsToEmptyArray() {
        // Given: 빈 DTO 배열
        let emptyDTO: CityResponseDTO = []

        // When
        let mapper = CityMapper()
        let cities = mapper.map(emptyDTO)

        // Then
        #expect(cities.isEmpty, "빈 DTO 배열은 빈 City 배열로 변환되어야 합니다")
    }

    /// 엣지 케이스: 여러 도시가 포함된 DTO를 매핑하면 동일한 개수의 City 배열이 반환되어야 함
    @Test("다수 항목 CityResponseDTO는 동일 개수의 City 배열로 매핑되어야 함")
    func multipleDTOsMapsToSameCountArray() {
        // Given: 3개 도시 스텁 DTO
        let stubDTO: CityResponseDTO = [
            CityItemDTO(name: "Seoul",   lat: 37.5665, lon: 126.9780, country: "KR"),
            CityItemDTO(name: "Busan",   lat: 35.1796, lon: 129.0756, country: "KR"),
            CityItemDTO(name: "Incheon", lat: 37.4563, lon: 126.7052, country: "KR"),
        ]

        // When
        let mapper = CityMapper()
        let cities = mapper.map(stubDTO)

        // Then
        #expect(cities.count == 3, "3개의 DTO 항목은 3개의 City 엔티티로 변환되어야 합니다")
        #expect(cities[0].name == "Seoul")
        #expect(cities[1].name == "Busan")
        #expect(cities[2].name == "Incheon")
    }
}
