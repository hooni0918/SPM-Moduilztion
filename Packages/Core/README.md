# Core 패키지

## 역할
모든 모듈이 공유하는 기반 유틸리티를 제공합니다. 의존성이 없는 최하위 레이어입니다.

## 구성 요소

### AppError
앱 전역 에러 타입입니다. Clean Architecture에서 각 레이어의 에러를 하나의 타입으로 통합합니다.

```swift
public enum AppError: Error, Sendable, Equatable {
    case networkFailure(String)
    case apiKeyMissing
    case parsingError(String)
    case unknown(String)
}
```

### AppLogger
`os.Logger`를 래핑한 구조화된 로거입니다.

## 의존성
없음 (최하위 레이어)

## 설계 결정

### 단일 에러 타입
각 레이어별로 별도 에러 타입을 만드는 대신 단일 `AppError`를 사용하는 이유:
- **장점**: 상위 레이어에서 에러 처리를 단순화, 패턴 매칭이 명확
- **단점**: 새 에러 케이스 추가 시 모든 모듈 재컴파일 필요
- **트레이드오프**: 이 프로젝트 규모에서는 단순함이 더 중요

### Foundation import
`LocalizedError` 프로토콜 채택을 위해 Foundation을 import합니다.
순수한 Swift only 구현을 원한다면 errorDescription 계산 프로퍼티를 별도 확장으로 분리할 수 있습니다.
