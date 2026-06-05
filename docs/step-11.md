# Step 11 · SPM → Tuist 마이그레이션

## 목표
로컬 SPM 패키지(`Packages/`)로 구성한 모듈 그래프를, **모듈·의존성·소스·테스트·링크 방식을 그대로 유지**한 채 Tuist 멀티프로젝트 워크스페이스로 재현한다.

## 설계 의도
- 빌드 도구만 SPM + XcodeGen(`project.yml`) → **Tuist**로 교체한다. 아키텍처(DDD 레이어, 의존성 방향)는 손대지 않는다.
- 각 모듈을 **독립 `.xcodeproj`**(워크스페이스에서 파란 프로젝트)로 분리해, Xcode 네비게이터에서 모듈 경계가 한눈에 보이게 한다.
- 모듈 간 의존성·보일러플레이트는 `ProjectDescriptionHelpers`의 헬퍼 한 곳에서 정의해 중복을 없앤다.
- SPM `.library`는 기본 정적 링크이므로, Tuist 모듈도 `.staticFramework`로 맞춰 산출물 타입까지 동일하게 만든다.

## 대안 및 트레이드오프
| 방법 | 장점 | 단점 |
|------|------|------|
| 단일 `Project.swift` (모듈 = 타겟) | 설정 최소 | 모듈이 한 프로젝트의 폴더로만 보임(파란 분리 ✗) |
| 멀티프로젝트 Workspace (채택) | 모듈마다 독립 프로젝트, 경계 명확 | 매니페스트 파일 수 증가 |
| SPM 유지 | 추가 툴 의존 없음 | `.xcodeproj` 구성 재현성·리소스/스킴 제어 약함 |

## 디렉터리 구조
```
Workspace.swift                         # 앱 + 7개 모듈 프로젝트를 묶는 워크스페이스
Tuist.swift                             # Tuist 프로젝트 설정
Tuist/ProjectDescriptionHelpers/
  Module.swift                          # Project.module / .module(_:) 헬퍼, modulePaths 맵
WeatherApp/
  Project.swift                         # app 타겟 (Secrets.xcconfig 주입)
  Info.plist
  Sources/                              # WeatherAppApp, ContentView, AppDependencies
Modules/
  Foundation/{Core, Networking}/        # 여러 모듈이 모인 레이어만 폴더로 묶음
  Domain/                               # 단일 모듈은 Modules 바로 아래
  Data/
  DesignSystem/
  Features/{FeatureWeather, FeatureSearch}/
```
각 모듈 폴더는 `Project.swift` + `Sources/` + `Tests/`를 가진다.

## 의존성 그래프 (SPM과 동일)
```
WeatherApp ── Core, Networking, Domain, Data, DesignSystem, FeatureWeather, FeatureSearch
Networking ── Core
Domain ───── Core
DesignSystem ─ Core
Data ─────── Core, Domain, Networking
FeatureWeather ─ Core, Domain, DesignSystem
FeatureSearch ── Core, Domain, DesignSystem
```
테스트 타겟: `DataTests` ← Data·Core·Domain, `FeatureWeatherTests`/`FeatureSearchTests` ← 자신·Core·Domain.

## SPM ↔ Tuist 매핑
| 개념 | SPM | Tuist |
|------|-----|-------|
| 모듈 선언 | `Packages/<M>/Package.swift`의 `.library` | `Modules/.../<M>/Project.swift`의 `Project.module(...)` |
| 모듈 간 의존 | `.package(path: "../Core")` + `dependencies: ["Core"]` | `.module("Core")` |
| 앱 프로젝트 | XcodeGen `project.yml` | `WeatherApp/Project.swift` |
| 워크스페이스 | (없음, Package 그래프) | `Workspace.swift` |
| 산출물 타입 | `.library` (기본 static) | `.staticFramework` |
| API 키 주입 | `Secrets.xcconfig` → Info.plist | `.relativeToRoot("Secrets.xcconfig")` |

## 단계별 지시

### 1. 사전 준비
```bash
brew install tuist          # 또는 mise use tuist
cp Secrets.xcconfig.template Secrets.xcconfig   # 최초 1회, 실제 키 입력
```

### 2. 프로젝트 생성
```bash
tuist generate             # WeatherApp.xcworkspace 생성 + Xcode 오픈
```

### 3. 빌드 / 테스트
```bash
tuist build WeatherApp --configuration Debug
tuist test Data --configuration Debug
```

### 4. 의존성 그래프 확인
```bash
tuist graph --format png   # graph.png 생성 (앱이 최상단, Core가 최하단)
```

## 동등성 검증 결과
원본 SPM(main 브랜치)과 직접 대조한 결과:
- 소스 `.swift` 파일: **41개 일치 (diff 0)**
- 모듈 7개 + 앱 의존성: **동일**
- 테스트 타겟 의존성: **동일**
- 링크 방식: `.staticFramework` = SPM `.library`(static)

## 완료 기준
- [ ] `tuist generate`로 워크스페이스 + 8개 `.xcodeproj`(앱 1 + 모듈 7) 생성
- [ ] `tuist build WeatherApp` 성공 (7개 모듈 정적 링크)
- [ ] `tuist test` 전 모듈 green
- [ ] 네비게이터에서 모듈이 파란 프로젝트로 분리되고 레이어별로 그룹핑됨
- [ ] 생성물(`*.xcodeproj`, `*.xcworkspace`, `Derived/`)은 `.gitignore` 대상, 매니페스트만 커밋
- [ ] SPM 대비 모듈·의존성·소스 집합 동일함을 확인
