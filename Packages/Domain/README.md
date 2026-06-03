# Domain

## 모듈 소개

`Domain`은 Clean Architecture의 핵심 계층으로, **비즈니스 규칙과 엔터티만을 순수하게 담는 모듈**입니다.

이 모듈은 외부 세계(네트워크, 데이터베이스, UI)를 **전혀 알지 못합니다.** `Data`나 `Networking` 모듈을 절대 import하지 않습니다. 비즈니스 규칙(Value Object 불변식)과 도메인 에러(`DomainError`)를 **자기 자신이 소유**하므로, 이제 `Core`조차 import하지 않습니다.

> **핵심 제약**: `Domain`은 `Data` 또는 `Networking`을 import하면 안 됩니다. 이는 Clean Architecture의 가장 중요한 경계입니다.

> **이전과의 차이**: 과거에는 도시명 검증 규칙을 `Core.String.isValidCityQuery`에, 에러를 `Core.WeatherError`에 의존했습니다. 지금은 검증을 `CityName` Value Object 생성자가, 에러를 `DomainError`가 담당해 도메인 규칙이 전부 이 모듈 안에 모여 있습니다.

---

## 설계 의도

### Repository 패턴

`Domain`은 데이터 접근을 `WeatherRepository` 프로토콜로 추상화합니다. 구체적인 구현체(네트워크 호출, 캐시 등)는 `Data` 모듈이 담당하며, `Domain`은 프로토콜 인터페이스만 알고 있습니다. 이 덕분에 테스트 시 Mock 구현체를 손쉽게 주입할 수 있습니다.

### 순수 Swift 엔터티 (No JSON Annotations)

`CurrentWeather`, `Forecast`, `ForecastItem`은 `Codable`, `@CodingKey`, `@objc` 등 직렬화 어노테이션을 일절 사용하지 않습니다. 엔터티는 외부 데이터 형식(JSON 구조)에 의존하지 않아야 하며, JSON 매핑은 `Data` 계층의 DTO(Data Transfer Object)에서 처리합니다.

이 설계는 다음을 보장합니다:
- API 응답 구조가 바뀌어도 `Domain` 엔터티는 변경하지 않아도 됩니다.
- 엔터티가 네트워크 계층 세부사항에 오염되지 않습니다.

### Value Object로 원시값 집착(Primitive Obsession) 제거

엔터티는 `String`·`Double`·`Int` 같은 원시 타입 대신 **Value Object**로 구성됩니다. 검증 규칙을 생성자에 가두어 **"잘못된 상태를 표현 자체가 불가능"** 하게 만드는 것이 목표입니다.

- 도시명은 `CityName` — 공백 제거 후 2자 미만이면 생성 자체가 실패(`throw`)합니다. "유효한 CityName 인스턴스"는 곧 "이미 검증을 통과한 값"입니다.
- 습도는 `Humidity` — 0~100% 범위를 벗어나면 생성이 실패합니다.
- 온도는 `Temperature` — 섭씨를 단일 원천으로 두고 화씨 변환·반올림·표시 포맷을 한곳에 캡슐화합니다.
- 날씨 상태는 `WeatherCondition` — 항상 함께 다니는 아이콘 코드와 설명을 하나로 묶습니다.

### 에러 계층 분리 (DomainError vs NetworkError)

도메인은 자신만의 `DomainError`를 정의합니다. HTTP 상태코드·JSON 디코딩 같은 인프라 세부사항은 담지 않습니다. 인프라 에러(`Networking.NetworkError`)는 `Data` 계층의 `WeatherRepositoryImpl`이 `DomainError`로 번역(anti-corruption)하므로, **Domain은 네트워크를 끝까지 모릅니다.**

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
│  - 공통 유틸리티 (날짜·문자열) ※ Domain은 미사용 │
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

### Value Objects

원시 타입을 감싸 도메인 규칙을 생성자에 가둔 값 객체들입니다. (`Sources/Domain/ValueObjects/`)

#### `CityName`
도시명. "공백 제거 후 2자 이상"이라는 규칙을 생성자가 강제하므로, 인스턴스가 존재한다는 것 자체가 "검증을 통과했다"는 뜻입니다.

```swift
public struct CityName: Equatable, Sendable, CustomStringConvertible {
    public let value: String
    public init(_ raw: String) throws   // 2자 미만이면 throw DomainError.invalidCityName
}
```

#### `Temperature`
온도. 섭씨를 단일 원천으로 저장하고 변환·표시 로직을 한곳에 모읍니다.

```swift
public struct Temperature: Equatable, Sendable {
    public let celsius: Double
    public init(celsius: Double)
    public var fahrenheit: Double      // 화씨 변환
    public var roundedCelsius: Int     // 반올림 정수
    public var displayCelsius: String  // "22°"
}
```

#### `Humidity`
습도. 0~100% 불변식을 생성자에서 강제합니다.

```swift
public struct Humidity: Equatable, Sendable {
    public let percentage: Int
    public init(_ percentage: Int) throws   // 범위 밖이면 throw DomainError.invalidHumidity
    public var display: String              // "60%"
}
```

#### `WeatherCondition`
항상 함께 다니는 아이콘 코드와 설명을 하나로 묶은 값 객체입니다. (SF Symbol 매핑은 표현 계층의 책임)

```swift
public struct WeatherCondition: Equatable, Sendable {
    public let iconCode: String     // OpenWeatherMap 코드 (예: "01d")
    public let description: String  // "맑음"
    public init(iconCode: String, description: String)
}
```

---

### DomainError

도메인 어휘로만 표현하는 에러입니다. HTTP 상태코드·JSON 디코딩 같은 인프라 세부사항은 담지 않습니다. (인프라 에러 `Networking.NetworkError`는 `Data` 계층이 이 타입으로 번역)

```swift
public enum DomainError: Error, Equatable, Sendable {
    case invalidCityName            // CityName 규칙 위반
    case invalidHumidity(Int)       // Humidity 범위 위반
    case cityNotFound               // 도시 조회 실패
    case weatherUnavailable(reason: String)  // 그 외 — 인프라 사유는 문자열에만 은닉
}
// LocalizedError 채택, 한국어 errorDescription 제공
```

---

### Entities

엔터티는 원시값 대신 위 Value Object들로 구성됩니다. → 빈 도시명·범위 밖 습도 같은 잘못된 상태가 **표현 자체가 불가능**합니다.

#### `CurrentWeather`
현재 날씨를 나타내는 값 타입입니다.

```swift
public struct CurrentWeather: Equatable, Sendable {
    public let city: CityName
    public let temperature: Temperature
    public let humidity: Humidity
    public let condition: WeatherCondition
    public let measuredAt: Date
}
```

#### `Forecast` / `ForecastItem`
5일 예보 컬렉션 및 3시간 단위 예보 항목입니다.

```swift
public struct Forecast: Equatable, Sendable {
    public let city: CityName
    public let items: [ForecastItem]  // 최대 40개 항목
}

public struct ForecastItem: Equatable, Sendable {
    public let date: Date
    public let temperature: Temperature
    public let condition: WeatherCondition
}
```

두 타입 모두 테스트/프리뷰용 `stub()` 팩토리 메서드를 제공합니다. (원시값 파라미터를 받아 내부에서 VO 생성)

---

### Repository Protocol

#### `WeatherRepository`
데이터 접근을 추상화하는 핵심 프로토콜입니다. 구체 구현은 `Data` 모듈의 `WeatherRepositoryImpl`이 담당합니다.

파라미터로 원시 `String`이 아닌 `CityName` Value Object를 받아 도메인 언어로 말합니다.

```swift
public protocol WeatherRepository: Sendable {
    func fetchCurrentWeather(city: CityName) async throws -> CurrentWeather
    func fetchForecast(city: CityName) async throws -> Forecast
}
```

---

### Use Cases

UI 경계에서는 원시 `String`을 받되, **검증은 곧 `CityName` 생성**입니다. `try CityName(cityName)`이 실패하면 `DomainError.invalidCityName`을 던집니다. 검증 로직이 별도 if문이나 String 확장에 흩어지지 않고 Value Object 하나로 수렴합니다.

#### `FetchCurrentWeatherUseCase`
특정 도시의 현재 날씨를 가져오는 유스케이스입니다.

```swift
public struct FetchCurrentWeatherUseCase: Sendable {
    public init(repository: some WeatherRepository)

    public func execute(cityName: String) async throws -> CurrentWeather {
        let city = try CityName(cityName)   // 검증 = VO 생성
        return try await repository.fetchCurrentWeather(city: city)
    }
}
```

#### `FetchForecastUseCase`
특정 도시의 5일 예보를 가져오는 유스케이스입니다. 동일하게 `CityName` 생성으로 검증합니다.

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
| `Foundation` | 허용 | `Date`, `String` 등 Swift 표준 타입 |

### 절대 금지 의존성

| 모듈 | 금지 이유 |
|------|-----------|
| `Data` | Data는 Domain을 구현하는 계층. 역방향 의존은 순환 참조이자 Clean Architecture 위반 |
| `Networking` | 네트워크 세부사항은 인프라 계층. Domain이 알아서는 안 됨 |
| `FeatureWeather` (또는 기타 Feature) | Presentation 계층. Domain은 UI를 알지 못함 |

```swift
// 올바른 예
import Foundation // OK (Core조차 필요 없어짐 — 검증·에러를 Domain이 자체 소유)

// 절대 금지
import Data       // NEVER
import Networking // NEVER
```

> Domain 모듈에서 `import Data` 또는 `import Networking`이 발견되면 즉시 제거해야 합니다. 이는 Clean Architecture의 핵심 경계 위반입니다.
