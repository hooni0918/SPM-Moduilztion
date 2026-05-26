/// 도시 엔티티 - Clean Architecture의 Enterprise Business Rule
/// DTO와 분리된 순수 도메인 모델
public struct City: Sendable, Equatable, Hashable {
    /// 도시명 (영문)
    public let name: String
    /// 국가 코드 (예: "KR", "US")
    public let country: String
    /// 위도
    public let latitude: Double
    /// 경도
    public let longitude: Double

    public init(name: String, country: String, latitude: Double, longitude: Double) {
        self.name = name
        self.country = country
        self.latitude = latitude
        self.longitude = longitude
    }

    /// 표시용 전체 도시명 (예: "Seoul, KR")
    public var displayName: String {
        "\(name), \(country)"
    }
}
