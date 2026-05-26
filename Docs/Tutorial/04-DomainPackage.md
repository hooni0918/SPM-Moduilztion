# Step 04: Domain 패키지 - Clean Architecture의 핵심

## 목표
- Domain 레이어가 왜 중심에 있어야 하는지 이해하기
- 의존성 역전 원칙(DIP)을 Repository 패턴으로 구현하기
- 비즈니스 규칙을 Use Case로 캡슐화하기

## 4-1. Domain이란?

Clean Architecture에서 Domain은 **기업 비즈니스 규칙**의 영역입니다.
- 외부 프레임워크(UI, Database, Network)에 의존하지 않음
- Swift 표준 라이브러리만 사용 (Foundation 최소화)
- 가장 안정적이고 변경이 드문 레이어

## 4-2. 엔티티 정의

```swift
// City.swift - 도시를 표현하는 순수 Swift 값 타입
public struct City: Sendable, Equatable, Hashable {
    public let name: String
    public let country: String
    public let latitude: Double
    public let longitude: Double
}
```

**왜 struct인가?** 값 타입은 복사 시 독립적인 복사본을 생성해 의도치 않은 변경을 방지합니다.

## 4-3. Repository 프로토콜 (의존성 역전)

```swift
// Domain에서 프로토콜 정의
public protocol WeatherRepository: Sendable {
    func searchCities(query: String) async throws -> [City]
}

// Data에서 구현 (Domain은 Data를 모름!)
public final class WeatherRepositoryImpl: WeatherRepository {
    // ...OpenWeatherMap API 호출 구현
}
```

**핵심**: Domain이 Data에 의존하는 게 아니라, Data가 Domain에 의존합니다!

## 4-4. Use Case

```swift
public struct SearchCityUseCase: Sendable {
    private let repository: any WeatherRepository

    public func execute(query: String) async throws -> [City] {
        guard query.count >= 2 else { return [] }  // 비즈니스 규칙!
        return try await repository.searchCities(query: query)
    }
}
```

Use Case는 **단일 책임**의 비즈니스 규칙을 캡슐화합니다.

## 4-5. Package.swift 의존성 규칙

```swift
// Domain/Package.swift
dependencies: [
    .package(path: "../Core"),
    // ❌ Data나 Networking을 절대 추가하지 마세요!
],
```

## 배운 내용
- 의존성 역전 원칙(DIP): 추상(프로토콜)에 의존, 구현체에 의존하지 않음
- Use Case 패턴: 비즈니스 규칙의 단일 진입점
- Clean Architecture의 의존성 방향 규칙
