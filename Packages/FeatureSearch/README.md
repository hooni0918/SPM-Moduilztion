# FeatureSearch 패키지

## 역할
도시 검색 기능을 담당하는 독립적인 프레젠테이션 모듈입니다.

## 구성 요소

### SearchViewModel
`@Observable` + `@MainActor`를 사용한 상태 관리:
- `searchQuery`: 검색어 바인딩
- `searchResults`: 검색 결과 목록
- `isLoading`: 로딩 상태
- `errorMessage`: 에러 메시지

300ms 디바운스로 사용자가 타이핑 중에 과도한 API 호출을 방지합니다.

### SearchView
SwiftUI로 구현된 검색 화면:
- 검색창 (SF Symbols 아이콘)
- 검색 결과 목록 (도시명, 국가 코드)
- 로딩/에러/빈 결과 상태 처리

## 의존성
```
FeatureSearch → Core, Domain, DesignSystem
```

Domain의 `SearchCityUseCase`를 주입받아 사용합니다.

## 설계 결정

### @Observable vs ObservableObject
Swift 5.9+의 `@Observable`을 사용하면 `@Published` 없이 프로퍼티 변경을 추적합니다.
`ObservableObject` 대비 성능이 향상되고 코드가 더 간결해집니다.
