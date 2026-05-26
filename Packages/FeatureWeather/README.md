# FeatureWeather

현재 날씨와 5일 예보를 동시에 로드하여 표시하는 Feature 모듈입니다.

## 모듈 소개

`FeatureWeather` 모듈은 선택된 도시의 현재 날씨 정보와 5일간의 예보를 화면에 표시하는 역할을 담당합니다. 두 가지 API 호출을 병렬로 실행하여 로딩 시간을 최소화하고, 결과를 하나의 화면에서 통합하여 보여줍니다.

Feature 모듈로서 **화면 단위의 완결된 기능**을 캡슐화하며, Domain 프로토콜을 통해서만 데이터에 접근합니다.

## 설계 의도

### withTaskGroup을 통한 병렬 로드

현재 날씨와 예보는 서로 독립된 API 엔드포인트에서 가져옵니다. 두 요청을 순차 실행하면 불필요한 대기 시간이 발생합니다.

`withTaskGroup`을 사용하면 두 요청을 동시에 실행하고 모두 완료된 시점에 결과를 한번에 반영할 수 있습니다. 어느 한 쪽이 실패해도 나머지 결과는 정상적으로 수집되며, 에러 처리 전략을 태스크 그룹 수준에서 일관되게 관리할 수 있습니다.

```swift
await withTaskGroup(of: WeatherTask.self) { group in
    group.addTask { .current(try await fetchCurrentWeather()) }
    group.addTask { .forecast(try await fetchForecast()) }
    for await result in group { /* 결과 병합 */ }
}
```

### MVVM + @Observable

`@Observable` 매크로로 ViewModel을 구성하여 뷰가 실제로 사용하는 프로퍼티만 정밀하게 추적합니다. `@MainActor` 격리로 UI 상태 변경의 스레드 안전성을 컴파일 타임에 보장합니다.

### Data / Networking 미참조 원칙

FeatureWeather는 `WeatherRepository` 같은 Domain 프로토콜만 주입받습니다. 구체적인 네트워크 구현은 App 타겟의 Composition Root에서 주입하므로, 이 모듈은 서버 통신 방식과 완전히 분리됩니다.

## 대안 및 트레이드오프

| 방식 | 장점 | 단점 | 선택 여부 |
|---|---|---|---|
| **withTaskGroup** (현재) | 진정한 병렬 실행, 부분 결과 스트리밍 가능, 에러 처리 집중화 | 코드 구조가 async let보다 다소 복잡 | 선택 |
| async let | 문법 단순, 가독성 높음 | 두 작업이 정확히 동시에 시작·대기, 태스크 수가 동적으로 변하면 적용 어려움 | 미선택 (작업 수가 고정인 단순 케이스엔 충분) |
| 순차 실행 (await 직렬) | 구현 가장 단순 | 전체 로딩 시간 = 요청1 + 요청2, 사용자 경험 저하 | 미선택 |

## 주요 타입

### WeatherViewModel

```swift
@Observable
@MainActor
final class WeatherViewModel {
    var currentWeather: CurrentWeather?  // 현재 날씨 Domain Entity
    var forecast: [ForecastItem]         // 5일 예보 목록
    var isLoading: Bool                  // 로딩 중 여부
    var errorMessage: String?            // 오류 메시지 (nil이면 정상)
}
```

`loadWeather(for city:)` 메서드에서 `withTaskGroup`을 사용해 현재 날씨와 예보를 병렬로 로드합니다.

### WeatherRootView

`WeatherViewModel`을 주입받아 현재 날씨 섹션과 5일 예보 리스트를 구성합니다. 로딩 중에는 스켈레톤 또는 ProgressView를, 오류 발생 시 `DesignSystem`의 `ErrorView`를 표시합니다.

## 의존성

```
Core
Domain
DesignSystem
```

`Data`, `Networking` 모듈은 절대 import하지 않습니다.

## 테스트 실행

```bash
swift test --filter FeatureWeatherTests
```
