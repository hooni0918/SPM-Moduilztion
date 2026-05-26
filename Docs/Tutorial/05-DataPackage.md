# Step 05: Data 패키지 - DTO와 Repository 구현

## 목표
- OpenWeatherMap API 응답 JSON을 Swift 타입으로 디코딩하기
- DTO와 Domain 엔티티를 분리하는 이유 이해하기
- WeatherRepository 프로토콜 구현하기

## 5-1. DTO vs 엔티티

| | DTO (Data Transfer Object) | Domain Entity |
|--|--|--|
| 위치 | Data 레이어 | Domain 레이어 |
| 역할 | API 응답 JSON 파싱 | 비즈니스 로직 |
| 변경 빈도 | API 스펙 변경 시 | 비즈니스 규칙 변경 시 |
| 예시 | `CityItemDTO` (lat, lon) | `City` (latitude, longitude) |

## 5-2. CityResponseDTO 구현

OpenWeatherMap Geocoding API 응답:
```json
[
  {
    "name": "Seoul",
    "local_names": {"ko": "서울"},
    "lat": 37.5665,
    "lon": 126.9780,
    "country": "KR"
  }
]
```

Swift 구현:
```swift
public typealias CityResponseDTO = [CityItemDTO]

public struct CityItemDTO: Decodable, Sendable {
    public let name: String
    public let lat: Double
    public let lon: Double
    public let country: String
    public let state: String?
    // local_names는 불필요하여 선언하지 않음 (자동 무시)
}
```

**핵심**: `Decodable`은 기본적으로 알 수 없는 키를 무시합니다.
`local_names` 딕셔너리는 선언하지 않아도 디코딩이 성공합니다.

## 5-3. 매퍼 패턴

```swift
public struct CityMapper: Sendable {
    public func map(_ dto: CityItemDTO) -> Domain.City {
        Domain.City(
            name: dto.name,
            country: dto.country,
            latitude: dto.lat,   // API의 lat → 의미 있는 이름으로 변환
            longitude: dto.lon
        )
    }
}
```

## 5-4. 테스트 작성

```swift
@Test("유효한 JSON에서 Seoul이 디코딩되어야 함")
func validJSONDecodesCityNameAsSeoul() throws {
    let json = """[{"name":"Seoul","lat":37.5,"lon":126.9,"country":"KR"}]"""
    let cities = try JSONDecoder().decode(CityResponseDTO.self, from: Data(json.utf8))
    
    #expect(cities.contains { $0.name == "Seoul" })
}
```

## 배운 내용
- DTO 패턴: API 스펙과 도메인 모델의 결합도를 낮춤
- Swift `Decodable`: 알 수 없는 키 자동 무시
- CodingKeys: snake_case ↔ camelCase 매핑
- 매퍼 패턴: 변환 로직의 단일 책임화
