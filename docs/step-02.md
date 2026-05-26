# Step 02 · Core 모듈

## 목표
공통 유틸리티, 익스텐션, 기반 타입을 담는 `Core` 모듈을 만든다.

## 설계 의도
- 다른 모듈들이 공통으로 필요한 것(Date 포맷터, 문자열 유틸 등)을 한 곳에 모아 중복을 방지한다.
- Core는 어떤 비즈니스 로직도 포함하지 않는다. 순수 유틸리티만 담는다.
- Core는 다른 내부 모듈에 의존하지 않는다. 의존성 그래프의 가장 아래쪽에 위치한다.

## 대안 및 트레이드오프
| 방법 | 장점 | 단점 |
|------|------|------|
| 단일 Core 모듈 | 단순함 | 모듈 커질수록 재사용 경계 모호 |
| CoreUtils + CoreUI 분리 | 역할 분리 명확 | 모듈 수 증가, 의존 그래프 복잡 |
| App 타겟에 직접 포함 | 설정 불필요 | 다른 모듈에서 재사용 불가 |

## Package.swift 예시
```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Core",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "Core", targets: ["Core"]),
    ],
    targets: [
        .target(
            name: "Core",
            path: "Sources/Core",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
        .testTarget(
            name: "CoreTests",
            dependencies: ["Core"],
            path: "Tests/CoreTests"
        ),
    ]
)
```

## 주요 구성 요소
- `DateFormatter+Extension.swift` — 날씨 앱에서 쓰는 날짜 포맷 헬퍼
- `String+Extension.swift` — 공백 trim, 유효성 체크 등
- `Result+Extension.swift` — async/await 친화적 헬퍼

## 완료 기준
- [ ] Core 모듈 Package.swift 생성
- [ ] 최소 2개 유틸리티 구현
- [ ] Swift Testing으로 happy/failure 쌍 2개 이상 작성
