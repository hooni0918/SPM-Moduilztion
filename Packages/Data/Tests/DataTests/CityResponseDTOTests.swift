import Testing
@testable import Data
import Foundation

/// CityResponseDTO 디코딩 테스트
/// Sub-AC 1: OpenWeatherMap Geocoding API JSON을 CityResponseDTO로 올바르게 디코딩하는지 검증
@Suite("CityResponseDTO 디코딩 테스트")
struct CityResponseDTOTests {

    /// 실제 OpenWeatherMap Geocoding API 응답 형식의 JSON 샘플
    let seoulJSONString = """
    [
      {
        "name": "Seoul",
        "local_names": {
          "ko": "서울",
          "en": "Seoul",
          "ja": "ソウル"
        },
        "lat": 37.5665,
        "lon": 126.9780,
        "country": "KR",
        "state": "Seoul"
      },
      {
        "name": "Seoul",
        "lat": 37.5326,
        "lon": 127.0246,
        "country": "KR"
      }
    ]
    """

    /// 해피패스: 유효한 JSON에서 Seoul 도시 이름이 올바르게 디코딩되는지 확인
    /// Sub-AC 1의 핵심 검증: 디코딩된 DTO 중 하나의 name 필드가 "Seoul"이어야 함
    @Test("유효한 JSON에서 Seoul 도시 이름이 올바르게 디코딩되어야 함")
    func validJSONDecodesCityNameAsSeoul() throws {
        let jsonData = Data(seoulJSONString.utf8)
        let decoder = JSONDecoder()

        let cities = try decoder.decode(CityResponseDTO.self, from: jsonData)

        #expect(cities.isEmpty == false, "디코딩된 도시 목록이 비어있지 않아야 합니다")
        let hasSeoul = cities.contains { $0.name == "Seoul" }
        #expect(hasSeoul, "디코딩된 결과에 'Seoul'이라는 이름의 도시가 포함되어야 합니다")
    }

    /// 해피패스: 위도/경도 좌표가 올바르게 디코딩되는지 확인
    @Test("Seoul의 위도와 경도가 올바르게 디코딩되어야 함")
    func validJSONDecodesSeoulCoordinates() throws {
        let jsonData = Data(seoulJSONString.utf8)
        let decoder = JSONDecoder()

        let cities = try decoder.decode(CityResponseDTO.self, from: jsonData)
        let seoul = try #require(cities.first { $0.name == "Seoul" })

        #expect(seoul.lat == 37.5665, "위도가 37.5665이어야 합니다")
        #expect(seoul.lon == 126.9780, "경도가 126.9780이어야 합니다")
        #expect(seoul.country == "KR", "국가 코드가 'KR'이어야 합니다")
    }

    /// 엣지 케이스: 빈 JSON 배열을 디코딩하면 빈 배열이 반환되어야 함
    @Test("빈 JSON 배열은 빈 CityResponseDTO로 디코딩되어야 함")
    func emptyJSONArrayDecodesAsEmptyArray() throws {
        let emptyJSON = "[]"
        let jsonData = Data(emptyJSON.utf8)
        let decoder = JSONDecoder()

        let cities = try decoder.decode(CityResponseDTO.self, from: jsonData)

        #expect(cities.isEmpty, "빈 JSON 배열은 빈 목록으로 디코딩되어야 합니다")
    }

    /// 엣지 케이스: state 필드가 없는 경우 nil로 디코딩되는지 확인
    @Test("state 필드가 없는 경우 nil로 디코딩되어야 함")
    func missingStateFieldDecodesAsNil() throws {
        let jsonWithoutState = """
        [
          {
            "name": "Seoul",
            "lat": 37.5326,
            "lon": 127.0246,
            "country": "KR"
          }
        ]
        """
        let jsonData = Data(jsonWithoutState.utf8)
        let decoder = JSONDecoder()

        let cities = try decoder.decode(CityResponseDTO.self, from: jsonData)
        let seoul = try #require(cities.first)

        #expect(seoul.state == nil, "state 필드가 없으면 nil이어야 합니다")
        #expect(seoul.name == "Seoul")
    }
}
