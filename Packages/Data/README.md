# Data

네트워크 응답(DTO)을 Domain Entity로 변환하는 책임을 지며, Domain 계층의 Repository 프로토콜 구현체를 제공하는 모듈입니다.

## 모듈 소개

`Data` 모듈은 외부 세계(네트워크)와 도메인 규칙 사이의 경계를 담당합니다. 서버에서 받은 JSON 구조를 그대로 나타내는 DTO(Data Transfer Object)를 Mapper를 통해 Domain Entity로 변환하고, `WeatherRepositoryImpl`을 통해 `Domain`이 선언한 Repository 프로토콜을 실제로 구현합니다.

전체 모듈 구조에서 **Domain과 Networking을 동시에 import하는 유일한 모듈**입니다. 이 경계 역할 덕분에 상위 Feature 모듈들은 네트워크 세부 사항을 전혀 알지 못해도 됩니다.

## 설계 의도

### DTO + Mapper 패턴 (VO 생성 = 검증 지점)

서버 응답 형태와 앱 내부 모델을 분리하기 위해 DTO와 Mapper를 명시적으로 분리했습니다.

- **DTO**는 `Codable`만 채택하며 서버 스펙을 그대로 반영합니다. 서버 응답 키 이름이 바뀌어도 DTO만 수정하면 됩니다.
- **Mapper**는 DTO → Domain Entity 변환 로직을 한 곳에 모읍니다. 엔터티가 Value Object(`CityName`·`Temperature`·`Humidity`·`WeatherCondition`)로 구성되고 VO 생성자가 불변식을 검증하므로, **Mapper는 `throws`** 입니다. 즉 매핑 시점이 곧 도메인 불변식 검증 시점입니다.
- Domain Entity는 `Codable`을 채택하지 않으므로 직렬화 세부 사항이 도메인 계층으로 누수되지 않습니다.

```swift
enum WeatherMapper {
    static func toDomain(_ dto: CurrentWeatherDTO) throws -> CurrentWeather {
        CurrentWeather(
            city: try CityName(dto.name),                 // 2자 미만이면 throw
            temperature: Temperature(celsius: dto.main.temp),
            humidity: try Humidity(dto.main.humidity),     // 0~100 밖이면 throw
            condition: WeatherCondition(iconCode: dto.weather.first?.icon ?? "",
                                        description: dto.weather.first?.description ?? ""),
            measuredAt: Date(timeIntervalSince1970: dto.dt)
        )
    }
    static func toDomain(_ dto: ForecastDTO) throws -> Forecast { /* 동일 패턴 */ }
}
```

### 에러 번역 — Anti-Corruption Boundary

`WeatherRepositoryImpl`은 네트워크에서 올라온 **인프라 에러(`Networking.NetworkError`)를 도메인 에러(`Domain.DomainError`)로 번역**합니다. 이 경계 덕분에 Domain 계층은 HTTP 상태코드·JSON 디코딩 같은 세부사항을 전혀 모릅니다.

```swift
public func fetchCurrentWeather(city: CityName) async throws -> CurrentWeather {
    do {
        let request = try WeatherEndpoint.currentWeather(cityName: city.value, apiKey: apiKey).asURLRequest()
        let dto: CurrentWeatherDTO = try await httpClient.perform(request)
        return try WeatherMapper.toDomain(dto)
    } catch let error as NetworkError {
        throw Self.mapToDomain(error)   // 인프라 → 도메인 번역
    }
}
```

| NetworkError (인프라) | → DomainError (도메인) |
|---|---|
| `.notFound` (404) | `.cityNotFound` |
| `.unauthorized` (401/403) | `.weatherUnavailable(reason: "API 키 …")` |
| `.missingAPIKey` | `.weatherUnavailable(reason: "API 키 미설정 …")` |
| `.decodingFailed` | `.weatherUnavailable(reason: "데이터 형식 …")` |
| `.server(code)` | `.weatherUnavailable(reason: "서버 오류 (코드: …)")` |
| `.unexpectedResponse` / `.invalidURL` | `.weatherUnavailable(reason: "네트워크 응답 …")` |

> Repository 메서드 시그니처도 원시 `String`이 아닌 `CityName`을 받습니다(`fetchCurrentWeather(city:)`). 이미 검증된 값만 데이터 계층에 도달합니다.

### 캐싱 제외 (Pure Network-to-Domain Mapping)

현재 구현에는 의도적으로 캐싱 레이어를 포함하지 않습니다.

- 캐싱 정책(TTL, 무효화 전략 등)은 비즈니스 규칙에 가깝기 때문에, 필요 시 Domain 또는 별도 Cache 모듈에서 결정하도록 합니다.
- Data 모듈의 단일 책임을 "네트워크 데이터 → Domain 변환"으로 명확히 유지합니다.

### 의존성 단방향 유지

```
Networking  →  Data  →  Domain
```

Data는 Domain을 알지만, Domain은 Data를 모릅니다. Feature 모듈은 Domain 프로토콜만 바라봅니다.

## 대안 및 트레이드오프

| 방식 | 장점 | 단점 | 선택 여부 |
|---|---|---|---|
| **DTO + Mapper** (현재) | 서버 스펙 변경 격리, 매핑 로직 테스트 용이 | 보일러플레이트 증가 | 선택 |
| Domain Entity Decodable 직접 채택 | 파일 수 감소, 단순함 | 서버 키 변경 시 Domain 수정 필요, 관심사 혼재 | 미선택 |
| Repository + DataSource 분리 | Remote/Local 소스 교체 용이 | 현 규모에서 과도한 추상화 | 미선택 (캐싱 도입 시 재검토) |

## 주요 타입

| 타입 | 역할 |
|---|---|
| `CurrentWeatherDTO` | 현재 날씨 API 응답을 나타내는 Codable DTO |
| `ForecastDTO` | 5일 예보 API 응답 최상위 DTO |
| `ForecastItemDTO` | 예보 목록의 개별 항목 DTO |
| `WeatherMapper` | DTO → Domain Entity 변환 정적 메서드 모음 |
| `WeatherRepositoryImpl` | `WeatherRepository` 프로토콜 구현체 |

## 의존성

```
Domain
Networking
```

Data 소스는 `Domain`·`Networking`(+`Foundation`)만 import합니다. (리팩터링 이전엔 `Core.WeatherError` 때문에 Core도 import했으나, 에러가 `DomainError`/`NetworkError`로 분리되며 불필요해졌습니다. `Package.swift`의 Core 의존성은 정리 대상으로 남아 있습니다.) App 타겟이나 Feature 모듈은 절대 참조하지 않습니다.

## 테스트 실행

```bash
swift test --filter DataTests
```
