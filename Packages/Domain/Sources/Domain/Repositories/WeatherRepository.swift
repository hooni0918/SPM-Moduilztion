/// 날씨 데이터 접근을 위한 Repository 프로토콜
/// Domain 레이어에 정의 - Data 레이어가 구현
/// 의존성 역전 원칙(DIP)을 통해 Domain이 Data에 의존하지 않음
public protocol WeatherRepository: Sendable {
    /// 도시 검색
    /// - Parameter query: 검색할 도시명
    /// - Returns: 검색 결과 도시 목록
    func searchCities(query: String) async throws -> [City]

    /// 현재 날씨 조회
    /// - Parameters:
    ///   - latitude: 위도
    ///   - longitude: 경도
    /// - Returns: 현재 날씨 정보
    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather

    /// 5일 예보 조회
    /// - Parameters:
    ///   - latitude: 위도
    ///   - longitude: 경도
    /// - Returns: 5일치 예보 목록
    func fetchForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay]
}
