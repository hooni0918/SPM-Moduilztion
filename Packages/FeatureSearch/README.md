# FeatureSearch

도시 검색 화면의 UI와 비즈니스 로직을 담당하는 Feature 모듈입니다.

## 모듈 소개

`FeatureSearch` 모듈은 사용자가 날씨를 조회할 도시를 검색하고 선택하는 화면 전체를 캡슐화합니다. 검색어 입력, 결과 목록 표시, 도시 선택 이벤트 전달까지의 흐름을 책임집니다.

Feature 모듈답게 **화면 단위의 완결된 기능 단위**를 구성하며, Domain 프로토콜을 통해서만 데이터에 접근합니다.

## 설계 의도

### MVVM + @Observable + @MainActor

iOS 17+에서 도입된 `@Observable` 매크로를 사용하여 ViewModel을 구성합니다.

- `@Observable`은 `ObservableObject` + `@Published`보다 선언이 간결하고, 사용하는 프로퍼티만 자동으로 추적하여 불필요한 뷰 재렌더링을 줄입니다.
- ViewModel 전체를 `@MainActor`로 격리하여 UI 상태 변경이 항상 메인 스레드에서 일어남을 타입 수준에서 보장합니다. `DispatchQueue.main.async` 호출이 불필요합니다.

### Data / Networking 미참조 원칙

Feature 모듈은 Domain이 선언한 UseCase 또는 Repository 프로토콜만 주입받습니다. `Data`, `Networking` 모듈을 직접 import하면 구현 세부 사항이 화면 계층으로 누수됩니다. 의존성 주입은 App 타겟(또는 Composition Root)에서만 수행합니다.

```
App(Composition Root)
    ↓ 주입
FeatureSearch → Domain (프로토콜)
                    ↑ 구현
               Data → Networking
```

## 대안 및 트레이드오프

| 방식 | 장점 | 단점 | 선택 여부 |
|---|---|---|---|
| **MVVM + @Observable** (현재) | 선언 간결, 세밀한 추적으로 성능 우수, iOS 17+ 네이티브 | iOS 17 미만 미지원 | 선택 |
| TCA (The Composable Architecture) | 단방향 상태 흐름, 테스트 용이성 극대화 | 러닝 커브 높음, 외부 의존성 추가, 소규모 화면에서 과도한 보일러플레이트 | 미선택 |
| MVVM + ObservableObject | iOS 13+ 지원, 팀 내 익숙함 | 전체 뷰 재렌더링 빈번, `@Published` 선언 반복 | 미선택 |

## 주요 타입

### SearchViewModel

```swift
@Observable
@MainActor
final class SearchViewModel {
    var query: String           // 사용자 입력 검색어
    var selectedCity: City?     // 선택된 도시 (상위 뷰로 전달)
    var isLoading: Bool         // 검색 진행 중 여부
    var errorMessage: String?   // 오류 메시지 (nil이면 오류 없음)
}
```

### SearchView

`SearchViewModel`을 환경 또는 생성자 주입으로 받아 검색 UI를 렌더링합니다. 결과 목록 탭 시 `selectedCity`를 업데이트하여 부모 뷰에 선택 이벤트를 전달합니다.

## 의존성

```
Core
Domain
DesignSystem
```

`Data`, `Networking` 모듈은 절대 import하지 않습니다.

## 테스트 실행

```bash
swift test --filter FeatureSearchTests
```
