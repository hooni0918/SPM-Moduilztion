# Step 09 · Composition Root & DI

## 목표
수동 Composition Root 패턴으로 의존성을 조립한다. 외부 DI 프레임워크(Swinject, Needle 등)를 사용하지 않는다.

## 설계 의도
- `AppDependencies` 구조체가 앱 생명주기의 가장 바깥에서 모든 의존성을 생성하고 보유한다.
- 각 Feature 모듈은 필요한 UseCase만 주입받으며 구체 타입을 알지 못한다.
- SwiftUI의 `@Environment` 또는 init 주입 방식으로 ViewModel에 전달한다.

## 왜 수동 DI인가?
| 방법 | 장점 | 단점 |
|------|------|------|
| 수동 Composition Root (선택) | 외부 의존 없음, 컴파일 타임 안전 | 보일러플레이트 |
| Swinject | 편리, 런타임 등록 | 외부 의존, 런타임 오류 가능 |
| Needle (코드 생성) | 컴파일 타임 DI | 코드 생성 단계 필요 |
| Swift Macros 기반 DI | 최신 방식 | 매크로 학습 곡선 |

## Composition Root 구조
```swift
// App 타겟 내 (WeatherApp/)
@MainActor
final class AppDependencies {
    // Infrastructure
    private let httpClient: HTTPClient
    private let apiKey: String
    
    // Repository (구체 타입은 Data 모듈의 것)
    private let weatherRepository: WeatherRepository
    
    // UseCases
    let fetchCurrentWeatherUseCase: FetchCurrentWeatherUseCase
    let fetchForecastUseCase: FetchForecastUseCase
    let searchCityUseCase: SearchCityUseCase
    
    init() {
        self.apiKey = Bundle.main.infoDictionary?["OPENWEATHER_API_KEY"] as? String ?? ""
        self.httpClient = URLSessionHTTPClient()
        self.weatherRepository = WeatherRepositoryImpl(httpClient: httpClient, apiKey: apiKey)
        self.fetchCurrentWeatherUseCase = FetchCurrentWeatherUseCase(repository: weatherRepository)
        self.fetchForecastUseCase = FetchForecastUseCase(repository: weatherRepository)
        self.searchCityUseCase = SearchCityUseCase(repository: weatherRepository)
    }
}

// WeatherApp.swift
@main
struct WeatherApp: App {
    @State private var dependencies = AppDependencies()
    
    var body: some Scene {
        WindowGroup {
            RootView(dependencies: dependencies)
        }
    }
}
```

## 완료 기준
- [ ] AppDependencies 구현 (App 타겟)
- [ ] 외부 DI 프레임워크 미사용 확인
- [ ] Feature 모듈에 구체 타입 노출 없음 확인
- [ ] 앱 실행 및 날씨 데이터 표시 확인
