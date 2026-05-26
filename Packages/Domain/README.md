# Domain 패키지

## 역할
비즈니스 규칙의 핵심입니다. 외부 의존성 없이 순수한 Swift 타입으로만 구성됩니다.

## ⚠️ 의존성 규칙 (엄격히 준수)
**Domain은 Data 또는 Networking을 import해서는 안 됩니다.**  
이 규칙은 `Package.swift`의 의존성 선언으로 빌드 레벨에서 강제됩니다.

## 구성 요소

### Entities (엔티티)
- `City`: 도시 정보 (name, country, lat, lon)
- `CurrentWeather`: 현재 날씨 (temperature, feelsLike, description, iconCode)
- `ForecastDay`: 하루 예보 (date, highTemperature, lowTemperature, icon)

### Repository Protocol (저장소 프로토콜)
```swift
public protocol WeatherRepository: Sendable {
    func searchCities(query: String) async throws -> [City]
    func fetchCurrentWeather(latitude: Double, longitude: Double) async throws -> CurrentWeather
    func fetchForecast(latitude: Double, longitude: Double) async throws -> [ForecastDay]
}
```

### Use Cases (유스케이스)
- `SearchCityUseCase`: 도시 검색 (최소 2글자 검증 포함)
- `FetchWeatherUseCase`: 현재 날씨 + 예보 동시 조회 (`async let` 병렬 실행)

## 의존성
```
Domain → Core
```

## 설계 결정

### 의존성 역전 원칙(DIP)
`WeatherRepository`를 Domain에 정의하고 Data가 구현합니다.  
이를 통해 Data 레이어 없이도 Domain 로직을 테스트할 수 있습니다.

### async let 병렬 실행
`FetchWeatherUseCase`는 현재 날씨와 예보를 `async let`으로 동시에 요청합니다.
직렬 요청 대비 응답 시간을 ~50% 단축할 수 있습니다.
