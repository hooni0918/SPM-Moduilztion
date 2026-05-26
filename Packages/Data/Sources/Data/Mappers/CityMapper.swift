import Domain

/// CityItemDTO → City 엔티티 변환 매퍼
public struct CityMapper: Sendable {
    public init() {}

    /// DTO를 Domain 엔티티로 변환
    public func map(_ dto: CityItemDTO) -> Domain.City {
        Domain.City(
            name: dto.name,
            country: dto.country,
            latitude: dto.lat,
            longitude: dto.lon
        )
    }

    /// DTO 배열을 Domain 엔티티 배열로 변환
    public func map(_ dtos: CityResponseDTO) -> [Domain.City] {
        dtos.map { map($0) }
    }
}
