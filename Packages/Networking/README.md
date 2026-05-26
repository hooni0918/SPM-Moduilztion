# Networking

Clean Architecture SwiftUI 날씨 앱의 네트워크 계층 모듈입니다.  
OpenWeatherMap API와의 통신에 필요한 HTTP 클라이언트, 엔드포인트 정의, API 키 주입 전략을 제공합니다.

---

## 모듈 소개

`Networking` 모듈은 외부 API 호출과 관련된 모든 관심사를 캡슐화합니다.  
상위 레이어(Data, Feature 등)는 이 모듈이 노출하는 `HTTPClient` 프로토콜과 `WeatherEndpoint` 열거형만 알면 되며, URLSession 세부 구현에 의존하지 않습니다.

- **플랫폼**: iOS 17+, macOS 14+
- **Swift**: Swift 6 (strict concurrency)
- **의존성**: `Core` 모듈만

---

## 설계 의도

### API 키 주입 흐름: Secrets.xcconfig → Info.plist

API 키를 소스 코드에 직접 작성하지 않고, 아래 흐름으로 안전하게 주입합니다.

```
Secrets.xcconfig
    └─ OPENWEATHER_API_KEY = <실제 키>
         └─ Info.plist ($(OPENWEATHER_API_KEY) 참조)
              └─ Bundle.main.infoDictionary["OPENWEATHER_API_KEY"]
                   └─ APIKeyProvider.apiKey()
```

1. `Secrets.xcconfig` 파일에 API 키를 작성하고 `.gitignore`에 등록합니다.
2. Xcode 앱 타겟의 Info.plist에 `OPENWEATHER_API_KEY = $(OPENWEATHER_API_KEY)` 항목을 추가합니다.
3. 런타임에 `APIKeyProvider`가 `Bundle.main.infoDictionary`에서 키를 읽어옵니다.

SPM 테스트나 CI 환경처럼 번들을 사용할 수 없는 경우에는 환경 변수(`ProcessInfo`)로 폴백합니다.

### URLSession 기반 HTTP 클라이언트

`URLSessionHTTPClient`는 Swift Concurrency(`async/await`)를 활용해 HTTP 요청을 수행합니다.  
`HTTPClient` 프로토콜을 통해 추상화되어 있으므로, 테스트 시 Mock 구현체로 교체하기 쉽습니다.

---

## API 키 보안 전략

| 단계 | 방법 |
|------|------|
| 로컬 개발 | `Secrets.xcconfig`에 키 작성, `.gitignore`로 Git 추적 제외 |
| 빌드 시 주입 | xcconfig → Info.plist 빌드 설정 변수 확장 |
| 런타임 조회 | `Bundle.main.infoDictionary` 우선 조회 |
| CI/테스트 | 환경 변수 `OPENWEATHER_API_KEY` 폴백 |

> `APIKeyProvider`는 키 문자열이 빈 값이거나 미치환 상태(`$(OPENWEATHER_API_KEY)`)인 경우  
> `WeatherError.missingAPIKey`를 던져 런타임에 즉시 문제를 인지할 수 있도록 합니다.

---

## 대안 및 트레이드오프

### xcconfig (현재 채택)

**장점**
- API 키가 소스 코드와 완전히 분리됩니다.
- `.gitignore`만 올바르게 설정하면 Git 이력에 키가 노출되지 않습니다.
- 타겟별·환경별(Dev/Staging/Prod) 키 분기가 Build Configuration 수준에서 가능합니다.

**단점**
- Info.plist 설정 연결 과정이 초기 설정 시 번거롭습니다.
- 앱 바이너리를 분석하면 키가 노출될 수 있으므로 서버 프록시 방식보다는 보안 수준이 낮습니다.

---

### ProcessInfo (환경 변수)

**장점**
- SPM 패키지 테스트, CI/CD 파이프라인에서 별도 번들 없이 키를 주입할 수 있습니다.
- Docker, GitHub Actions 등 컨테이너 환경과 자연스럽게 통합됩니다.

**단점**
- 앱 타겟에서는 `Bundle`보다 키 관리 흐름이 덜 명시적입니다.
- macOS에서는 일부 도구가 환경 변수를 노출할 수 있습니다.

---

### Hardcoding (직접 작성)

**장점**
- 설정이 전혀 필요 없어 빠르게 프로토타이핑할 수 있습니다.

**단점**
- Git 이력에 키가 영구적으로 남습니다.
- 팀 협업 또는 오픈소스 환경에서 즉각적인 보안 사고로 이어집니다.
- **절대 사용하지 않아야 합니다.**

---

## 주요 구성 요소

### `HTTPClient` (프로토콜)

```swift
public protocol HTTPClient: Sendable {
    func perform<T: Decodable & Sendable>(_ request: URLRequest) async throws -> T
}
```

네트워크 요청을 추상화하는 프로토콜입니다.  
`Data` 모듈의 Repository는 이 프로토콜에만 의존하므로, 실제 네트워크 호출과 Mock을 쉽게 교체할 수 있습니다.

---

### `URLSessionHTTPClient` (구현체)

```swift
public final class URLSessionHTTPClient: HTTPClient {
    public init(session: URLSession = .shared)
    public func perform<T: Decodable & Sendable>(_ request: URLRequest) async throws -> T
}
```

`URLSession`을 사용한 기본 구현체입니다.  
HTTP 상태 코드에 따라 적절한 `WeatherError`를 던지며, 응답 데이터를 `JSONDecoder`로 디코딩합니다.

| 상태 코드 | 처리 |
|-----------|------|
| 200–299 | 정상 디코딩 후 반환 |
| 404 | `WeatherError.cityNotFound` |
| 그 외 | `WeatherError.networkFailure(statusCode:)` |

---

### `WeatherEndpoint` (열거형)

```swift
public enum WeatherEndpoint {
    case currentWeather(cityName: String, apiKey: String)
    case forecast(cityName: String, apiKey: String)

    public func asURLRequest() throws -> URLRequest
}
```

OpenWeatherMap API의 엔드포인트를 선언적으로 정의합니다.  
각 케이스는 `asURLRequest()`를 호출하면 완성된 `URLRequest`를 반환합니다.

| 케이스 | 경로 | 설명 |
|--------|------|------|
| `currentWeather` | `/weather` | 도시명 기준 현재 날씨 조회 |
| `forecast` | `/forecast` | 5일 / 3시간 간격 예보 조회 (최대 40개 항목) |

공통 쿼리 파라미터: `units=metric`, `lang=kr`

---

### `APIKeyProvider` (유틸리티)

```swift
public enum APIKeyProvider {
    public static func apiKey() throws -> String
}
```

환경에 따라 API 키를 조회하는 단일 진입점입니다.

**조회 우선순위**
1. `Bundle.main.infoDictionary["OPENWEATHER_API_KEY"]` — 앱 타겟 (xcconfig 주입)
2. `ProcessInfo.processInfo.environment["OPENWEATHER_API_KEY"]` — SPM 테스트 / CI

두 곳 모두에서 유효한 키를 찾지 못하면 `WeatherError.missingAPIKey`를 던집니다.

---

## 의존성

```
Networking
    └─ Core   (WeatherError, 도메인 공통 타입)
```

`Core` 모듈만 의존합니다. `Feature`, `Data` 등 상위 레이어는 이 모듈을 단방향으로 참조합니다.

---

## 사용 예시

```swift
// 1. API 키 획득
let apiKey = try APIKeyProvider.apiKey()

// 2. 엔드포인트 → URLRequest 생성
let request = try WeatherEndpoint.currentWeather(cityName: "Seoul", apiKey: apiKey).asURLRequest()

// 3. HTTP 요청 수행
let client: HTTPClient = URLSessionHTTPClient()
let dto: CurrentWeatherDTO = try await client.perform(request)
```
