/// 도시 검색 Repository 프로토콜
/// Domain 레이어에 정의 — Data 레이어가 구현
/// 의존성 역전 원칙(DIP): Domain은 Data/Networking에 의존하지 않음
public protocol SearchRepository: Sendable {
    /// 도시 이름으로 검색
    /// - Parameter query: 검색할 도시명 (예: "Seoul")
    /// - Returns: 검색 결과 City 도메인 엔티티 배열
    func search(query: String) async throws -> [City]
}
