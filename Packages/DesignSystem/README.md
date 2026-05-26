# DesignSystem

앱 전체에서 사용하는 UI 컴포넌트, 색상 토큰, 타이포그래피를 한 곳에서 관리하는 모듈입니다.

## 모듈 소개

`DesignSystem` 모듈은 Feature 모듈들이 공통으로 사용하는 시각적 빌딩 블록을 제공합니다. 색상, 서체, 아이콘, 카드 등 재사용 가능한 SwiftUI 뷰 컴포넌트를 중앙화하여 Feature 모듈 간 UI 일관성을 유지하고 중복 구현을 방지합니다.

## 설계 의도

### Feature 모듈들의 공통 UI 재사용

`FeatureWeather`, `FeatureSearch` 등 여러 Feature 모듈이 동일한 색상 팔레트와 컴포넌트를 공유해야 합니다. DesignSystem을 별도 모듈로 분리하면 Feature 모듈끼리 서로를 참조하지 않고도 일관된 UI를 구성할 수 있습니다.

### SwiftUI 기반

UIKit 래퍼 없이 순수 SwiftUI로 구성합니다. ViewModifier, PreferenceKey 등 SwiftUI 네이티브 패턴을 활용하여 컴포넌트를 조합하기 용이하게 만듭니다.

### 에셋 카탈로그 없이 코드로 색상 정의

Asset Catalog의 xcassets 파일은 SPM 모듈에서 번들 처리가 복잡해질 수 있습니다. 색상 값을 코드(`Color` 리터럴 또는 hex 확장)로 직접 정의하면 빌드 설정과 무관하게 어느 환경에서도 예측 가능하게 동작합니다.

### Core에만 의존

DesignSystem은 Domain이나 Data를 알 필요가 없습니다. `Core` 유틸리티(공통 확장, 상수 등)만 참조하여 의존 방향을 최하위로 유지합니다.

## 대안 및 트레이드오프

| 방식 | 장점 | 단점 | 선택 여부 |
|---|---|---|---|
| **독립 DesignSystem 모듈** (현재) | Feature 간 공유 용이, 명확한 소유권 | 초기 모듈 설정 비용 | 선택 |
| App 타겟에 포함 | 설정 단순 | Feature 모듈에서 참조 불가, Preview 느림 | 미선택 |
| ViewModifier 중심 구성 | 조합 유연성 높음 | 컴포넌트 단위 재사용이 불편, API 표면이 넓어짐 | 부분 활용 (Modifier와 View 혼합) |
| xcassets 에셋 카탈로그 | Xcode 색상 미리보기 지원 | SPM 번들 설정 복잡, 플랫폼 간 차이 | 미선택 |

## 주요 컴포넌트

| 타입 | 역할 |
|---|---|
| `WeatherColors` | 앱 전체 색상 토큰 정의 (배경, 강조, 텍스트 등) |
| `WeatherTypography` | 폰트 크기·굵기·줄간격 스타일 정의 |
| `TemperatureView` | 온도 값을 포맷하여 표시하는 재사용 뷰 |
| `WeatherIconView` | 날씨 코드에 따라 SF Symbol 또는 커스텀 아이콘을 렌더링하는 뷰 |
| `ForecastCard` | 단일 예보 항목(날짜·아이콘·온도)을 카드 형태로 표시 |
| `ErrorView` | 에러 메시지와 재시도 버튼을 포함하는 공통 오류 화면 |

## 의존성

```
Core
```

DesignSystem은 Core만 import합니다. Domain, Data, Networking, Feature 모듈을 참조하지 않습니다.

## 테스트 실행

```bash
swift test --filter DesignSystemTests
```
