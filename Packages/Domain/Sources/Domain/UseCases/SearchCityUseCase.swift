import Core

/// 도시 검색 유스케이스
/// Application Business Rule - Repository를 통해 도시 검색 수행
public struct SearchCityUseCase: Sendable {
    private let repository: any WeatherRepository

    public init(repository: any WeatherRepository) {
        self.repository = repository
    }

    /// 도시 검색 실행
    /// - Parameter query: 검색어 (최소 2글자)
    /// - Returns: 도시 목록
    public func execute(query: String) async throws -> [City] {
        let trimmed = query.trimmingCharacters(in: .whitespaces)
        guard trimmed.count >= 2 else {
            return []
        }
        return try await repository.searchCities(query: trimmed)
    }
}
