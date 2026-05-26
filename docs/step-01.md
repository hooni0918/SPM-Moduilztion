# Step 01 · 프로젝트 초기 설정

## 목표
Xcode 16+ 에서 빈 iOS App 타겟을 생성하고 `Packages/` 디렉터리 구조를 잡는다.

## 설계 의도
- **단일 Xcode 프로젝트 + 로컬 SPM 패키지** 조합을 선택했다.
- Xcode workspace 없이 Package.swift 의존성 그래프만으로 모듈 간 관계를 표현한다.
- `Packages/` 루트 하나에 모든 모듈을 넣어 경로 관리 복잡도를 낮춘다.

## 대안 및 트레이드오프
| 방법 | 장점 | 단점 |
|------|------|------|
| 단일 Xcode 프로젝트 + 로컬 SPM | 설정 간단, Xcode 통합 완벽 | 모듈 수 증가 시 빌드 시간 ↑ |
| 별도 패키지 리포 + 원격 의존 | 버전 독립적 배포 | 개발 중 버전 관리 번거로움 |
| Tuist/XcodeGen | 설정 재현성 | 학습 곡선, 툴 의존성 추가 |

## 단계별 지시

### 1. Xcode App 타겟 생성
```
File > New > Project > iOS > App
Product Name: WeatherApp
Bundle Identifier: com.example.weatherapp
Interface: SwiftUI
Language: Swift
```

### 2. 배포 타겟 설정
```
WeatherApp 타겟 > General > Minimum Deployments: iOS 17.0
```

### 3. Swift 6 Strict Concurrency 활성화
```
Build Settings > Swift Language Version: Swift 6
SWIFT_STRICT_CONCURRENCY = complete
```

### 4. Packages/ 디렉터리 생성
```bash
mkdir -p Packages/{Core,Networking,Domain,Data,DesignSystem,FeatureSearch,FeatureWeather}
```

## 완료 기준
- [ ] WeatherApp 타겟이 iOS 17+ 에서 빌드 성공
- [ ] Packages/ 디렉터리 구조 생성 완료
- [ ] Swift 6 strict concurrency 설정 완료
