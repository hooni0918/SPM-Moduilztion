import Foundation

/// OpenWeatherMap Geocoding API 응답 DTO
/// API 엔드포인트: GET https://api.openweathermap.org/geo/1.0/direct?q={city}&limit=5&appid={key}
///
/// 예시 응답:
/// ```json
/// [
///   {
///     "name": "Seoul",
///     "local_names": {"ko": "서울"},
///     "lat": 37.5665,
///     "lon": 126.9780,
///     "country": "KR",
///     "state": "Seoul"
///   }
/// ]
/// ```
///
/// CityResponseDTO는 CityItemDTO 배열의 타입 별칭입니다.
/// 이 DTO는 Domain 엔티티(City)로 변환됩니다.
public typealias CityResponseDTO = [CityItemDTO]

/// 개별 도시 검색 결과 DTO
public struct CityItemDTO: Decodable, Sendable {
    /// 도시명 (영문, 예: "Seoul")
    public let name: String
    /// 위도
    public let lat: Double
    /// 경도
    public let lon: Double
    /// 국가 코드 (예: "KR")
    public let country: String
    /// 주/도 (일부 국가만 제공)
    public let state: String?

    // local_names는 다국어 이름 딕셔너리이므로 필요 시 추가 가능
    // 현재 구현에서는 영문명(name)만 사용

    public init(name: String, lat: Double, lon: Double, country: String, state: String? = nil) {
        self.name = name
        self.lat = lat
        self.lon = lon
        self.country = country
        self.state = state
    }
}
