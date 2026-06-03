# Core

Clean Architecture 기반 SwiftUI 날씨 앱을 구성하는 7개 SPM 모듈 중 **최하위 기반 계층**입니다.
다른 내부 모듈에 대한 의존성이 없으며, 앱 전반에서 공통으로 사용하는 타입·유틸리티를 제공합니다.

---

## 모듈 소개

Core는 날씨 앱의 모든 모듈이 공유해야 하는 **순수 Swift 코드**만을 담습니다.

- 특정 UI 프레임워크(SwiftUI, UIKit)에 의존하지 않습니다.
- 네트워크·데이터 계층에도 의존하지 않습니다.
- Swift 6 Concurrency(strict concurrency checking) 를 완전히 준수합니다.

주요 역할은 다음 두 가지입니다.

1. **날씨 도메인 전용 날짜 포맷** — 여러 모듈이 동일한 문자열 형식을 출력하도록 `DateFormatter` 인스턴스를 한 곳에서 정의합니다.
2. **문자열 유틸리티** — 도시명 입력 정제에 사용하는 공백 제거·빈 값 처리 로직을 재사용 가능한 `String` 확장으로 제공합니다.

---

## 설계 의도

### 의존성 없는 기반 계층

Clean Architecture에서 도메인 계층은 외부 세부사항을 몰라야 합니다. Core는 그보다 더 아래에 위치하는 **공통 인프라 계층**입니다. 어떤 모듈도 Core → 다른 내부 모듈 방향의 의존성을 만들지 않으므로, 순환 의존성이 구조적으로 불가능합니다.

### 날짜 포맷의 단일 진실 공급원(Single Source of Truth)

`DateFormatter` 인스턴스 생성은 비용이 큽니다. 각 모듈이 독립적으로 인스턴스를 생성하면 포맷 불일치와 성능 저하가 동시에 발생합니다. Core에 `static let` 으로 한 번만 생성해 공유함으로써 두 문제를 모두 해소합니다.

### 에러 타입을 Core에서 분리한 이유

과거 Core에는 `WeatherError` 라는 단일 에러 열거형이 있었습니다. 그러나 이 타입은 HTTP `statusCode`·JSON 디코딩 실패 같은 **인프라 개념**과 "도시를 찾을 수 없음" 같은 **도메인 개념**을 한 enum에 뒤섞고 있었습니다. 서로 다른 관심사가 한 타입에 묶이면 인프라 사정 변화가 도메인 어휘를 오염시키고, 그 반대도 일어납니다.

그래서 에러를 책임에 따라 두 곳으로 분리했습니다.

- `NetworkError` — Networking 모듈 소유. HTTP 상태 코드·디코딩 실패 등 **인프라 전용** 어휘만 표현합니다.
- `DomainError` — Domain 모듈 소유. 비즈니스 규칙 위반 등 **도메인 전용** 어휘만 표현합니다.

이 분리 이후 **Core는 더 이상 어떤 에러 타입도 소유하지 않습니다**. Core는 Clean Architecture의 한 "레이어"라기보다 표준 라이브러리를 확장하는 **Shared Kernel**에 가깝습니다. 따라서 에러처럼 계층별 의미가 명확한 타입은 그 의미를 가진 모듈(Domain·Networking)이 직접 소유하는 편이 옳습니다.

---

## 대안 및 트레이드오프

| 대안 | 선택하지 않은 이유 |
|---|---|
| 각 모듈에 `DateFormatter` 분산 정의 | 포맷 불일치 위험 ↑, 인스턴스 중복 생성으로 성능 저하 |
| `Foundation` 외 외부 라이브러리 사용 | Core의 의존성 없는 원칙을 깨뜨리며, 빌드 그래프 복잡도 증가 |
| 단일 `WeatherError` 를 Core에 유지 | 인프라 개념과 도메인 개념이 한 enum에 뒤섞여 관심사 분리 위배. `NetworkError`·`DomainError` 로 각 모듈이 소유하도록 분리함 |
| 도시명 검증 규칙을 Core `String` 확장에 유지 | "2자 이상" 같은 규칙은 도메인 규칙이므로 Domain 모듈의 `CityName` Value Object 가 소유하는 편이 옳음 |

Core가 커질 위험에 대한 트레이드오프: 모듈이 많아질수록 Core에 편의 코드를 몰아넣고 싶은 유혹이 생깁니다. **날씨 도메인에 직결되지 않은 범용 유틸리티는 Core에 추가하지 않는 것**을 원칙으로 합니다.

---

## 주요 구성 요소

### `DateFormatter+Extension`

날씨 앱 전용 `DateFormatter` 정적 인스턴스와 `Date` 헬퍼를 제공합니다.

| 이름 | 형식 예시 | 용도 |
|---|---|---|
| `DateFormatter.forecastDate` | `5월 27` | 5일 예보 카드 레이블 |
| `DateFormatter.currentWeatherFull` | `2024년 5월 27일 14:30` | 현재 날씨 상세 화면 |
| `Date.forecastLabel()` | `"5월 27"` | 예보 카드에서 바로 호출 |

```swift
// 사용 예
let label = Date().forecastLabel()                          // "5월 27"
let full  = DateFormatter.currentWeatherFull.string(from: Date()) // "2024년 5월 27일 14:30"
```

---

### `String+Extension`

도시명 입력 정제에 사용하는 두 가지 연산 프로퍼티입니다.

| 프로퍼티 | 반환 타입 | 동작 |
|---|---|---|
| `trimmed` | `String` | 앞뒤 공백·개행 제거 |
| `nilIfEmpty` | `String?` | 공백 제거 후 비어 있으면 `nil` |

```swift
// 사용 예
"  Seoul  ".trimmed          // "Seoul"
"   ".nilIfEmpty             // nil
"Seoul".nilIfEmpty           // "Seoul"
```

> 도시명의 "2자 이상" 같은 검증 규칙은 도메인 규칙이므로 Core가 아니라 Domain 모듈의 `CityName` Value Object 생성자가 소유합니다.

---

## 의존성

```
Core
  └─ (없음)  ← 가장 하위 계층, 내부 모듈 의존성 없음
```

외부 의존성도 없습니다. Swift 표준 라이브러리와 `Foundation` 만 사용합니다.

전체 모듈 의존성 그래프에서 Core는 항상 잎(leaf)이 아닌 **뿌리(root)** 역할을 합니다.

```
App
├── FeatureWeather  ──┐
├── FeatureSearch   ──┤
│   ├── DesignSystem  │
│   └── Domain ───────┤
│       └── Data ─────┤
│           └── Network
│               └── Core  ← 모든 화살표의 종착점
└── ...
```

---

## 테스트 실행 방법

### Xcode에서 실행

1. `SPM-Moduilztion` 루트 프로젝트를 Xcode로 엽니다.
2. 상단 스킴 선택기에서 `Core` 스킴을 선택합니다.
3. `Cmd + U` 로 테스트를 실행합니다.

### 터미널에서 실행

```bash
# Packages/Core 디렉토리에서
cd /Users/hoon/Desktop/SPM-Moduilztion/Packages/Core
swift test
```

특정 테스트 스위트만 실행하려면:

```bash
# String+Extension 테스트만
swift test --filter StringExtensionTests
```

### 테스트 구성

| 테스트 파일 | 스위트 | 테스트 수 |
|---|---|---|
| `StringExtensionTests.swift` | `String+Extension` | 4 |

모든 테스트는 Swift Testing 프레임워크(`@Suite`, `@Test`, `#expect`)를 사용합니다.
