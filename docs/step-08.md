# Step 08 · FeatureWeather 모듈

## 목표
현재 날씨와 5일 예보를 표시하는 `FeatureWeather` 모듈을 만든다.

## 설계 의도
- FeatureSearch와 동일한 MVVM + `@Observable` 패턴 적용.
- 현재 날씨(CurrentWeatherView)와 5일 예보(ForecastView)를 각각 독립 View로 구현.
- DesignSystem의 공통 컴포넌트(ForecastCard, TemperatureView)를 적극 활용.

## 모듈 의존성
```
FeatureWeather
  ├── Domain    (UseCase, Entity)
  ├── DesignSystem (공통 UI)
  └── Core      (유틸리티)
```

## 뷰 구성
```
WeatherRootView
  ├── CurrentWeatherSection
  │     ├── CityNameView
  │     ├── TemperatureView (DesignSystem)
  │     ├── WeatherIconView (DesignSystem)
  │     └── HumidityView
  └── ForecastSection
        └── ForEach ForecastCard (DesignSystem) × 5
```

## 대안 및 트레이드오프
| 방법 | 장점 | 단점 |
|------|------|------|
| 단일 ViewModel (선택) | 단순, 데이터 일관성 | ViewModel 커질 수 있음 |
| 현재날씨/예보 ViewModel 분리 | 역할 분리 | 부모-자식 데이터 동기화 복잡 |
| SwiftUI NavigationSplitView | 태블릿 최적화 | 폰 UI 추가 작업 필요 |

## 주요 타입
```swift
@MainActor
@Observable
public final class WeatherViewModel {
    public var currentWeather: CurrentWeather? = nil
    public var forecast: [ForecastItem] = []
    public var isLoading: Bool = false
    public var errorMessage: String? = nil
    
    private let fetchCurrentWeatherUseCase: FetchCurrentWeatherUseCase
    private let fetchForecastUseCase: FetchForecastUseCase
    
    public func loadWeather(for city: String) async
}

public struct WeatherRootView: View {
    @State private var viewModel: WeatherViewModel
    public var body: some View
}
```

## 완료 기준
- [ ] FeatureWeather 모듈 Package.swift 생성
- [ ] WeatherViewModel 구현
- [ ] CurrentWeatherSection, ForecastSection 뷰 구현
- [ ] `swift build` 단독 성공
- [ ] Swift Testing happy/failure 테스트 2쌍 이상
