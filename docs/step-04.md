# Step 04 · Domain 모듈

## 목표
비즈니스 규칙과 엔터티를 담는 `Domain` 모듈을 만든다. Clean Architecture의 핵심 원칙에 따라 **Data나 Networking을 절대 import하지 않는다**.

## 설계 의도
- Domain은 의존성 화살표의 중심이다. 모든 모듈이 Domain을 의존하지만, Domain은 아무것도 의존하지 않는다(Core 제외).
- 유스케이스(UseCase)는 Repository 프로토콜을 통해 데이터 접근을 추상화한다.
- 도메인 모델(Entity)은 JSON 디코딩 어노테이션 없이 순수 Swift 구조체로 정의한다.

## Clean Architecture 의존 방향
```
FeatureSearch ──┐
FeatureWeather ─┤──▶ Domain ◀── Data ──▶ Networking
                │        ▲
                └────────┘ (Core는 공유 유틸)
```

**Domain은 Data/Networking을 절대 import하지 않는다.**

## 대안 및 트레이드오프
| 접근 방식 | 장점 | 단점 |
|-----------|------|------|
| Repository 프로토콜 (선택) | 테스트 용이, 격리 완벽 | 보일러플레이트 |
| 도메인이 직접 네트워크 호출 | 코드 단순 | 테스트 어렵, Clean Architecture 위반 |
| Combine/Publisher 기반 | 리액티브 스트림 지원 | Swift 6 async/await 와 혼용 복잡 |

## 주요 타입
```swift
// Entity
public struct CurrentWeather: Sendable {
    public let cityName: String
    public let temperature: Double
    public let humidity: Int
    public let description: String
    public let iconCode: String
}

public struct ForecastItem: Sendable {
    public let date: Date
    public let minTemp: Double
    public let maxTemp: Double
    public let description: String
    public let iconCode: String
}

// Repository 프로토콜
public protocol WeatherRepository: Sendable {
    func currentWeather(for city: String) async throws -> CurrentWeather
    func forecast(for city: String) async throws -> [ForecastItem]
}

// UseCase
public struct FetchCurrentWeatherUseCase: Sendable {
    public let repository: WeatherRepository
    public func execute(city: String) async throws -> CurrentWeather
}
```

## 완료 기준
- [ ] Domain 모듈 Package.swift 생성 (Data/Networking 미포함)
- [ ] 순수 도메인 엔터티 정의
- [ ] Repository 프로토콜 정의
- [ ] UseCase 구현
- [ ] import Data, import Networking 없음 검증
