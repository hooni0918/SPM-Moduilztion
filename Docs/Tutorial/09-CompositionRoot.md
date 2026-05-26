# Step 09: Composition Root - 수동 의존성 주입

## 목표
- Composition Root 패턴 이해하기
- 제3자 DI 프레임워크 없이 의존성 그래프 조립하기
- 앱 시작점에서 모든 객체를 연결하는 방법

## 9-1. Composition Root란?

**Composition Root**는 앱에서 단 하나의 장소로, 모든 구현체를 알고 있으며
의존성 그래프를 조립하는 곳입니다.

```
WeatherAppApp (Composition Root)
    ↓ creates
HTTPClient
    ↓ injected into
WeatherRepositoryImpl
    ↓ injected into
SearchCityUseCase / FetchWeatherUseCase
    ↓ injected into
SearchViewModel / WeatherViewModel
    ↓ used by
SearchView / WeatherView
```

## 9-2. 구현

```swift
@main
struct WeatherAppApp: App {
    private let apiKey = Bundle.main.object(forInfoDictionaryKey: "OPENWEATHERMAP_API_KEY") as? String ?? ""

    var body: some Scene {
        WindowGroup {
            // Composition Root: 여기서 전체 의존성 그래프를 조립
            let client = HTTPClient()
            let repository = WeatherRepositoryImpl(httpClient: client, apiKey: apiKey)
            let searchUseCase = SearchCityUseCase(repository: repository)
            let viewModel = SearchViewModel(searchUseCase: searchUseCase)
            
            ContentView(searchViewModel: viewModel, apiKey: apiKey)
        }
    }
}
```

## 9-3. 왜 수동 DI인가?

| | 수동 DI (이 프로젝트) | DI 프레임워크 (Swinject 등) |
|--|--|--|
| 의존성 | 없음 | 외부 라이브러리 필요 |
| 학습 곡선 | 낮음 | 프레임워크 학습 필요 |
| 타입 안전성 | 컴파일 타임 확인 | 런타임 에러 가능 |
| 가시성 | 코드에서 명확 | 등록 코드와 사용 코드 분리 |
| 적합한 규모 | 소~중규모 앱 | 대규모 앱, 복잡한 스코프 |

**이 프로젝트에서 수동 DI를 선택한 이유**: 학습 목적의 프로젝트로 의존성 주입의 원리를
명확하게 보여주기 위해, 그리고 외부 의존성 없는 순수 Swift 구현을 위해.

## 배운 내용
- Composition Root: 의존성 조립의 단일 책임 장소
- 수동 DI: 프레임워크 없이 의존성 그래프 구성
- 의존성 주입의 장점: 테스트 가능성, 교체 용이성
