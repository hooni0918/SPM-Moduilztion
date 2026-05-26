# Step 03 · Networking 모듈

## 목표
OpenWeatherMap REST API와의 통신을 담당하는 `Networking` 모듈을 만든다.

## 설계 의도
- URLSession 기반의 제네릭 HTTP 클라이언트를 구현한다.
- API 키를 소스 코드에 직접 넣지 않고, `Secrets.xcconfig` + `Info.plist` 를 통해 주입한다.
- `URLRequest` 빌더 패턴으로 엔드포인트를 선언적으로 정의한다.

## API 키 보안 전략
```
Secrets.xcconfig (gitignore됨)
  └─ OPENWEATHER_API_KEY = your_key_here
       └─ Info.plist OPENWEATHER_API_KEY = $(OPENWEATHER_API_KEY)
            └─ Bundle.main.infoDictionary["OPENWEATHER_API_KEY"]
```

**왜 ProcessInfo 대신 Info.plist인가?**  
ProcessInfo 환경변수는 Xcode Scheme에 설정해야 하므로 팀원 설정 불일치가 발생한다.  
Info.plist + xcconfig는 빌드 시점 주입으로 일관성이 높다.

## 대안 및 트레이드오프
| 방법 | 장점 | 단점 |
|------|------|------|
| Secrets.xcconfig + Info.plist | 팀 일관성, git 안전 | xcconfig 설정 필요 |
| ProcessInfo (환경변수) | CI 친화적 | 팀원별 Scheme 설정 필요 |
| 하드코딩 | 빠름 | 보안 위험, git에 노출 |
| Keychain | 가장 안전 | 복잡도 ↑, 첫 실행 시 설정 필요 |

## 핵심 타입
```swift
// HTTPClient 프로토콜
public protocol HTTPClient: Sendable {
    func send<T: Decodable>(_ request: URLRequest) async throws -> T
}

// Endpoint 빌더
public struct WeatherEndpoint {
    public static func currentWeather(city: String, apiKey: String) -> URLRequest
    public static func forecast(city: String, apiKey: String) -> URLRequest
}
```

## 완료 기준
- [ ] Networking 모듈 Package.swift 생성
- [ ] HTTPClient 프로토콜 및 URLSession 구현체 작성
- [ ] Secrets.xcconfig 설정 및 .gitignore 등록
- [ ] Swift Testing으로 mock 기반 happy/failure 테스트 2쌍 이상
