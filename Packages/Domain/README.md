# Domain

## 모듈 소개

`Domain`은 Clean Architecture의 핵심 계층으로, **비즈니스 규칙과 엔터티만을 순수하게 담는 모듈**입니다.

이 모듈은 외부 세계(네트워크, 데이터베이스, UI)를 **전혀 알지 못합니다.** `Data`나 `Networking` 모듈을 절대 import하지 않으며, 오직 `Core`(공통 유틸리티/에러 타입)에만 의존합니다.

> **핵심 제약**: `Domain`은 `Data` 또는 `Networking`을 import하면 안 됩니다. 이는 Clean Architecture의 가장 중요한 경계입니다.

---

## 설계 의도

### Repository 패턴

`Domain`은 데이터 접근을 `WeatherRepository` 프로토콜로 추상화합니다. 구체적인 구현체(네트워크 호출, 캐시 등)는 `Data` 모듈이 담당하며, `Domain`은 프로토콜 인터페이스만 알고 있습니다. 이 덕분에 테스트 시 Mock 구현체를 손쉽게 주입할 수 있습니다.

### 순수 Swift 엔터티 (No JSON Annotations)

`CurrentWeather`, `Forecast`, `ForecastItem`은 `Codable`, `@CodingKey`, `@objc` 등 직렬화 어노테이션을 일절 사용하지 않습니다. 엔터티는 외부 데이터 형식(JSON 구조)에 의존하지 않아야 하며, JSON 매핑은 `Data` 계층의 DTO(Data Transfer Object)에서 처리합니다.

이 설계는 다음을 보장합니다:
- API 응답 구조가 바뀌어도 `Domain` 엔터티는 변경하지 않아도 됩니다.
- 엔터티가 네트워크 계층 세부사항에 오염되지 않습니다.

---

## Clean Architecture 의존 방향 다이어그램

```
┌─────────────────────────────────────────────────┐
│                  Presentation                   │
│           (FeatureWeather, SwiftUI)             │
└────────────────────┬────────────────────────────┘
                     │ depends on
                     ▼
┌─────────────────────────────────────────────────┐
│                    Domain                       │
│  - Entities (CurrentWeather, Forecast, ...)     │
│  - Repository Protocol (WeatherRepository)      │
│  - Use Cases (FetchCurrentWeather, ...)         │
│                                                 │
│  [Core만 import 허용 / Data·Networking 금지]    │
└────────────────────┬────────────────────────────┘
                     │ protocol 구현
                     ▼
┌─────────────────────────────────────────────────┐
│                     Data                        │
│  - DTO (WeatherResponseDTO, ...)                │
│  - Repository 구현체 (WeatherRepositoryImpl)    │
│  - Networking import 허용                       │
└────────────────────┬────────────────────────────┘
                     │ depends on
                     ▼
┌─────────────────────────────────────────────────┐
│                  Networking                     │
│  - HTTPClient, APIEndpoint, ...                 │
└─────────────────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────┐
│                    Core                         │
│  - WeatherError, 공통 유틸리티                  │
└─────────────────────────────────────────────────┘
```

의존성 화살표는 **항상 안쪽(Domain)을 향해야** 합니다. `Domain`은 어떤 모듈도 바라보지 않고, 외부 모듈이 `Domain`을 바라봅니다.

---

## 대안 및 트레이드오프

### 1. Repository Protocol vs. Direct Network Call

| 방식 | 장점 | 단점 |
|------|------|------|
| **Repository Protocol (채택)** | Domain이 네트워크에 독립적. Mock 주입 용이. 테스트 격리 완벽. | 보일러플레이트 증가 (Protocol + Impl 두 파일) |
| Direct Network Call | 코드량 최소화 | Domain이 Networking에 직접 의존 → Clean Architecture 위반 |

Repository 패턴은 초기 구조 비용이 있지만, 테스트 작성 용이성과 계층 독립성 유지라는 장기적 이점이 훨씬 큽니다.

### 2. Protocol 기반 UseCase vs. Combine/Reactive

| 방식 | 장점 | 단점 |
|------|------|------|
| **async/await + Protocol (채택)** | Swift 네이티브, 가독성 우수, Swift 6 Concurrency 호환 | Combine 연산자(merge, zip 등) 사용 불가 |
| Combine Publisher | 스트림 합성 강력 | Apple-specific, Swift 6 엄격한 동시성 규칙과 충돌 가능 |
| Combine + async/await 혼용 | 유연성 | 복잡도 급증 |

Swift 6 Strict Concurrency를 채택하는 이 프로젝트에서는 `async throws` + `Sendable` 기반 설계가 가장 자연스럽습니다.

### 3. Struct Entity vs. Class Entity

| 방식 | 장점 | 단점 |
|------|------|------|
| **Struct (채택)** | 값 타입, 자동 Equatable, Sendable 적합 | 대규모 복사 비용 (실제로는 미미) |
| Class | 참조 공유 가능 | 동시성 안전을 별도 보장해야 함 |

엔터티는 불변 값 객체(Value Object)이므로 struct가 이상적입니다.

---

## 주요 타입

### Entities

#### `CurrentWeather`
현재 날씨를 나타내는 값 타입입니다.

```swift
public struct CurrentWeather: Equatable, Sendable {
    public let cityName: String
    public let temperatureCelsius: Double
    public let humidity: Int          // 0–100 (%)
    public let description: String
    public let iconCode: String       // OpenWeatherMap 아이콘 코드 (예: "01d")
    public let measuredAt: Date
}
```

#### `Forecast` / `ForecastItem`
5일 예보 컬렉션 및 3시간 단위 예보 항목입니다.

```swift
public struct Forecast: Equatable, Sendable {
    public let cityName: String
    public let items: [ForecastItem]  // 최대 40개 항목
}

public struct ForecastItem: Equatable, Sendable {
    public let date: Date
    public let temperatureCelsius: Double
    public let description: String
    public let iconCode: String
}
```

두 타입 모두 테스트/프리뷰용 `stub()` 팩토리 메서드를 제공합니다.

---

### Repository Protocol

#### `WeatherRepository`
데이터 접근을 추상화하는 핵심 프로토콜입니다. 구체 구현은 `Data` 모듈의 `WeatherRepositoryImpl`이 담당합니다.

```swift
public protocol WeatherRepository: Sendable {
    func fetchCurrentWeather(cityName: String) async throws -> CurrentWeather
    func fetchForecast(cityName: String) async throws -> Forecast
}
```

---

### Use Cases

#### `FetchCurrentWeatherUseCase`
특정 도시의 현재 날씨를 가져오는 유스케이스입니다. 도시명 유효성 검사(공백 trim, 최소 2자)를 수행한 후 Repository에 위임합니다.

```swift
public struct FetchCurrentWeatherUseCase: Sendable {
    public init(repository: some WeatherRepository)
    public func execute(cityName: String) async throws -> CurrentWeather
}
```

#### `FetchForecastUseCase`
특정 도시의 5일 예보를 가져오는 유스케이스입니다. 동일한 도시명 유효성 검사를 수행합니다.

```swift
public struct FetchForecastUseCase: Sendable {
    public init(repository: some WeatherRepository)
    public func execute(cityName: String) async throws -> Forecast
}
```

두 유스케이스 모두 `WeatherRepository` 프로토콜에만 의존하므로, 테스트에서 Mock Repository를 주입하여 네트워크 없이 검증할 수 있습니다.

---

## 의존성

### 허용 의존성

| 모듈 | 허용 여부 | 이유 |
|------|-----------|------|
| `Core` | 허용 | 공통 에러 타입(`WeatherError`), 문자열 유틸리티 등 인프라 독립적 공유 코드 |
| `Foundation` | 허용 | `Date`, `String` 등 Swift 표준 타입 |

### 절대 금지 의존성

| 모듈 | 금지 이유 |
|------|-----------|
| `Data` | Data는 Domain을 구현하는 계층. 역방향 의존은 순환 참조이자 Clean Architecture 위반 |
| `Networking` | 네트워크 세부사항은 인프라 계층. Domain이 알아서는 안 됨 |
| `FeatureWeather` (또는 기타 Feature) | Presentation 계층. Domain은 UI를 알지 못함 |

```swift
// 올바른 예
import Core       // OK

// 절대 금지
import Data       // NEVER
import Networking // NEVER
```

> Domain 모듈에서 `import Data` 또는 `import Networking`이 발견되면 즉시 제거해야 합니다. 이는 Clean Architecture의 핵심 경계 위반입니다.
