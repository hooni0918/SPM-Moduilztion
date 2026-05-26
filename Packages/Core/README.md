# Core

Clean Architecture 기반 SwiftUI 날씨 앱을 구성하는 7개 SPM 모듈 중 **최하위 기반 계층**입니다.
다른 내부 모듈에 대한 의존성이 없으며, 앱 전반에서 공통으로 사용하는 타입·유틸리티를 제공합니다.

---

## 모듈 소개

Core는 날씨 앱의 모든 모듈이 공유해야 하는 **순수 Swift 코드**만을 담습니다.

- 특정 UI 프레임워크(SwiftUI, UIKit)에 의존하지 않습니다.
- 네트워크·데이터 계층에도 의존하지 않습니다.
- Swift 6 Concurrency(strict concurrency checking) 를 완전히 준수합니다.

주요 역할은 다음 세 가지입니다.

1. **날씨 도메인 전용 날짜 포맷** — 여러 모듈이 동일한 문자열 형식을 출력하도록 `DateFormatter` 인스턴스를 한 곳에서 정의합니다.
2. **문자열 유틸리티** — 도시명 입력 검증·정제 로직을 재사용 가능한 `String` 확장으로 제공합니다.
3. **전역 에러 타입** — 네트워크·파싱·도메인 에러를 단일 `WeatherError` 열거형으로 표현해 계층 간 에러 전파를 단순하게 만듭니다.

---

## 설계 의도

### 의존성 없는 기반 계층

Clean Architecture에서 도메인 계층은 외부 세부사항을 몰라야 합니다. Core는 그보다 더 아래에 위치하는 **공통 인프라 계층**입니다. 어떤 모듈도 Core → 다른 내부 모듈 방향의 의존성을 만들지 않으므로, 순환 의존성이 구조적으로 불가능합니다.

### 날짜 포맷의 단일 진실 공급원(Single Source of Truth)

`DateFormatter` 인스턴스 생성은 비용이 큽니다. 각 모듈이 독립적으로 인스턴스를 생성하면 포맷 불일치와 성능 저하가 동시에 발생합니다. Core에 `static let` 으로 한 번만 생성해 공유함으로써 두 문제를 모두 해소합니다.

### 에러 타입의 중앙화

에러 타입이 모듈마다 분산되면 상위 계층에서 `switch` 분기가 폭발적으로 늘어납니다. `WeatherError` 하나로 통일해 UI 계층이 단일 타입만 처리하도록 합니다.

---

## 대안 및 트레이드오프

| 대안 | 선택하지 않은 이유 |
|---|---|
| 각 모듈에 `DateFormatter` 분산 정의 | 포맷 불일치 위험 ↑, 인스턴스 중복 생성으로 성능 저하 |
| `Foundation` 외 외부 라이브러리 사용 | Core의 의존성 없는 원칙을 깨뜨리며, 빌드 그래프 복잡도 증가 |
| `WeatherError` 를 각 계층별로 분리 | UI 계층에서 에러 매핑 코드 중복 발생, 단일 책임 원칙 위배 |
| `String` 검증 로직을 ViewModel에 삽입 | 재사용 불가, 테스트 격리 어려움 |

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

도시명 입력 정제·검증에 사용하는 세 가지 연산 프로퍼티입니다.

| 프로퍼티 | 반환 타입 | 동작 |
|---|---|---|
| `trimmed` | `String` | 앞뒤 공백·개행 제거 |
| `nilIfEmpty` | `String?` | 공백 제거 후 비어 있으면 `nil` |
| `isValidCityQuery` | `Bool` | 공백 제거 후 2자 이상이면 `true` |

```swift
// 사용 예
"  Seoul  ".trimmed          // "Seoul"
"   ".nilIfEmpty             // nil
"Seoul".isValidCityQuery     // true
"S".isValidCityQuery         // false
```

---

### `WeatherError`

앱 전역 에러 열거형입니다. `Error`, `Equatable`, `Sendable`, `LocalizedError` 를 모두 채택합니다.

| 케이스 | 설명 |
|---|---|
| `.networkFailure(statusCode:)` | HTTP 오류 (상태 코드 포함) |
| `.cityNotFound` | 도시명 조회 실패 |
| `.decodingFailure` | JSON 디코딩 실패 |
| `.missingAPIKey` | API 키 미설정 |
| `.unknown(String)` | 그 외 예상치 못한 오류 |

```swift
// 사용 예
do {
    try await weatherService.fetch(city: "Seoul")
} catch let error as WeatherError {
    print(error.errorDescription ?? "")
}
```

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

# WeatherError 테스트만
swift test --filter WeatherErrorTests
```

### 테스트 구성

| 테스트 파일 | 스위트 | 테스트 수 |
|---|---|---|
| `StringExtensionTests.swift` | `String+Extension` | 6 |
| `WeatherErrorTests.swift` | `WeatherError` | 4 |

모든 테스트는 Swift Testing 프레임워크(`@Suite`, `@Test`, `#expect`)를 사용합니다.
