# Step 05 · Data 모듈

## 목표
Networking 모듈을 통해 받은 DTO를 Domain 엔터티로 변환하는 `Data` 모듈을 만든다.

## 설계 의도
- Data는 Repository 프로토콜의 구현체를 제공한다.
- DTO(Data Transfer Object)는 JSON 디코딩 구조체로, Domain 엔터티와 별도로 관리한다.
- 변환 로직(Mapper)을 통해 DTO → Domain 엔터티 변환을 명시적으로 수행한다.
- 캐싱은 이 모듈의 범위 밖이다(pure network-to-Domain mapping).

## 대안 및 트레이드오프
| 방법 | 장점 | 단점 |
|------|------|------|
| DTO + Mapper (선택) | 역할 분리, 테스트 용이 | 클래스 수 증가 |
| Domain Entity 직접 Decodable | 코드 단순 | Domain이 JSON 구조에 의존 |
| Repository + DataSource 분리 | 캐시 추가 용이 | 과설계 위험 |

## 주요 타입
```swift
// DTO (Decodable)
struct CurrentWeatherDTO: Decodable {
    let name: String
    let main: Main
    let weather: [Weather]
    
    struct Main: Decodable {
        let temp: Double
        let humidity: Int
    }
    struct Weather: Decodable {
        let description: String
        let icon: String
    }
}

// Mapper
enum WeatherMapper {
    static func toDomain(_ dto: CurrentWeatherDTO) -> CurrentWeather
    static func toDomain(_ dto: ForecastDTO) -> [ForecastItem]
}

// Repository 구현체
public final class WeatherRepositoryImpl: WeatherRepository, Sendable {
    private let httpClient: HTTPClient
    private let apiKey: String
    
    public func currentWeather(for city: String) async throws -> CurrentWeather
    public func forecast(for city: String) async throws -> [ForecastItem]
}
```

## 완료 기준
- [ ] Data 모듈 Package.swift 생성
- [ ] DTO 및 Mapper 구현
- [ ] WeatherRepositoryImpl 구현
- [ ] Swift Testing으로 Mapper happy/failure 테스트 2쌍 이상
