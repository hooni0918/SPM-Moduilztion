# Step 07 · FeatureSearch 모듈

## 목표
도시 이름을 입력하고 검색 결과를 선택하는 기능을 담는 `FeatureSearch` 모듈을 만든다.

## 설계 의도
- MVVM 패턴으로 구현한다. ViewModel은 `@MainActor` + `@Observable`로 Swift 6 준수.
- UseCase를 통해 Domain 계층을 호출하며, 직접 Repository를 참조하지 않는다.
- 모듈 자체가 단독으로 빌드·테스트 가능해야 한다.

## 모듈 의존성
```
FeatureSearch
  ├── Domain    (UseCase, Entity)
  ├── DesignSystem (공통 UI)
  └── Core      (유틸리티)
```

**FeatureSearch는 Data나 Networking을 import하지 않는다.**

## 대안 및 트레이드오프
| 방법 | 장점 | 단점 |
|------|------|------|
| MVVM + @Observable (선택) | iOS 17 네이티브, 단순 | iOS 16 이하 지원 불가 |
| MVVM + ObservableObject | 하위 호환 | @Published 보일러플레이트 |
| TCA(The Composable Architecture) | 테스트 우수 | 학습 곡선, 외부 의존 |

## 주요 타입
```swift
// ViewModel
@MainActor
@Observable
public final class SearchViewModel {
    public var searchQuery: String = ""
    public var searchResults: [SearchResult] = []
    public var isLoading: Bool = false
    public var errorMessage: String? = nil
    
    private let searchUseCase: SearchCityUseCase
    
    public func search() async
    public func selectCity(_ city: SearchResult)
}

// View
public struct SearchView: View {
    @State private var viewModel: SearchViewModel
    
    public init(viewModel: SearchViewModel)
    public var body: some View
}
```

## 완료 기준
- [ ] FeatureSearch 모듈 Package.swift 생성
- [ ] SearchViewModel 구현 (@MainActor, @Observable)
- [ ] SearchView SwiftUI 구현
- [ ] `swift build` 단독 성공
- [ ] Swift Testing happy/failure 테스트 2쌍 이상
