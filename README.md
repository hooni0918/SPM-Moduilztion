# WeatherApp — SPM 모듈화 Clean Architecture 실전 가이드

> iOS 17+ · Swift 6 · Xcode 16+ · SwiftUI  
> OpenWeatherMap API 기반 날씨 앱을 7개 SPM 모듈 Clean Architecture로 구축하는 레퍼런스 프로젝트

---

## 목차

1. [프로젝트 개요](#프로젝트-개요)
2. [아키텍처 구조](#아키텍처-구조)
3. [모듈 의존성 그래프](#모듈-의존성-그래프)
4. [빠른 시작](#빠른-시작)
5. [API 키 설정](#api-키-설정)
6. [테스트 실행](#테스트-실행)
7. [수동 QA 시나리오](#수동-qa-시나리오)
8. [모듈별 문서](#모듈별-문서)
9. [설계 의도 및 트레이드오프](#설계-의도-및-트레이드오프)
10. [튜토리얼 단계](#튜토리얼-단계)

---

## 프로젝트 개요

이 프로젝트는 **Clean Architecture + SPM 모듈화**를 실전에서 어떻게 적용하는지 보여주는 레퍼런스입니다.

### 핵심 기능

| 기능 | 설명 |
|------|------|
| 도시 검색 | 도시명 입력 후 날씨 조회 |
| 현재 날씨 | 온도, 습도, 날씨 상태, 아이콘 표시 |
| 5일 예보 | 3시간 단위 예보 카드 가로 스크롤 |
| 에러 처리 | 잘못된 도시명, 네트워크 오류 상태 표시 |
| 도시 전환 | 검색 → 날씨 탭 자동 전환 |

### 기술 스택

- **언어**: Swift 6 (strict concurrency)
- **UI**: SwiftUI (iOS 17+)
- **모듈화**: Swift Package Manager (로컬 패키지)
- **아키텍처**: Clean Architecture + MVVM
- **테스트**: Swift Testing (`@Test`, `@Suite`)
- **네트워킹**: URLSession + async/await
- **의존성 주입**: 수동 Composition Root (DI 프레임워크 미사용)

---

## 아키텍처 구조

```
┌─────────────────────────────────────────────────┐
│                   WeatherApp                     │
│            (Xcode App Target / UI 진입점)         │
│                AppDependencies                   │
│              (Composition Root)                  │
└────────────┬───────────────┬─────────────────────┘
             │               │
    ┌────────▼───────┐  ┌────▼────────────┐
    │  FeatureSearch │  │  FeatureWeather │
    │   SearchView   │  │  WeatherRootView│
    │  SearchViewModel  │  WeatherViewModel│
    └────────┬───────┘  └────┬────────────┘
             │               │
    ┌────────▼───────────────▼──────────────────┐
    │              Domain                        │
    │  Entities: CurrentWeather·Forecast·…       │
    │  ValueObjects: CityName·Temperature·       │
    │                Humidity·WeatherCondition   │
    │  DomainError (도메인 전용 에러)             │
    │  WeatherRepository (protocol)              │
    │  FetchCurrentWeatherUseCase·FetchForecast… │
    └────────────────────┬──────────────────────┘
                         │ implements
    ┌────────────────────▼──────────────────────┐
    │                 Data                       │
    │  CurrentWeatherDTO · ForecastDTO           │
    │  WeatherMapper                             │
    │  WeatherRepositoryImpl                     │
    └────────────────────┬──────────────────────┘
                         │
    ┌────────────────────▼──────────────────────┐
    │              Networking                    │
    │  HTTPClient (protocol)                     │
    │  URLSessionHTTPClient                      │
    │  WeatherEndpoint · APIKeyProvider          │
    │  NetworkError (인프라 전용 에러)            │
    └────────────────────┬──────────────────────┘
                         │
    ┌────────────────────▼──────────────────────┐
    │                 Core                       │
    │  DateFormatter+Extension                   │
    │  String+Extension (trimmed · nilIfEmpty)   │
    │  (에러 타입 없음 — Networking/Domain로 분리)│
    └───────────────────────────────────────────┘

    ┌─────────────────────────────────────────┐
    │             DesignSystem                 │
    │  WeatherColors · WeatherTypography       │
    │  TemperatureView · WeatherIconView       │
    │  ForecastCard · ErrorView                │
    └─────────────────────────────────────────┘
    (Feature 모듈이 의존, Core에만 의존)
```

---

## 모듈 의존성 그래프

```
WeatherApp
  ├── FeatureSearch → Domain → Core
  │                → DesignSystem → Core
  ├── FeatureWeather → Domain → Core
  │                 → DesignSystem → Core
  ├── Data → Domain → Core
  │       → Networking → Core
  └── (Composition Root에서 Data, Networking을 알고 있음)

Domain → Core (ONLY — Data/Networking import 절대 금지)
```

### 의존성 방향 원칙

| 규칙 | 이유 |
|------|------|
| Domain은 Data/Networking을 import하지 않는다 | Clean Architecture 핵심 원칙 |
| Feature 모듈은 Data/Networking을 직접 알지 않는다 | UseCase를 통해서만 데이터 접근 |
| Composition Root(AppDependencies)만 구체 타입을 안다 | 교체 용이성 |

---

## 빠른 시작

### 요구사항

- macOS 14+ (Sonoma 이상)
- Xcode 16+
- Swift 6.0+

### 1. 저장소 클론

```bash
git clone <repo-url>
cd SPM-Moduilztion
```

### 2. API 키 설정

[아래 섹션](#api-키-설정) 참고

### 3. Xcode에서 열기

> 먼저 [API 키 설정](#api-키-설정)의 `Secrets.xcconfig` 생성을 끝낸 뒤 여세요.
> `WeatherApp.xcodeproj`가 `Secrets.xcconfig`를 build configuration으로 참조하므로,
> 파일이 없으면 빌드 시 설정 파일 누락 오류가 납니다.

```bash
open WeatherApp.xcodeproj
```

Xcode에서 자동으로 로컬 SPM 패키지를 resolve합니다.

`WeatherApp.xcodeproj`는 [XcodeGen](https://github.com/yonaskolb/XcodeGen) 스펙
(`project.yml`)으로 생성됩니다. 의존성/설정을 바꾸려면 `project.yml`을 수정한 뒤
재생성하세요:

```bash
brew install xcodegen   # 최초 1회
xcodegen generate
```

### 4. 빌드 및 실행

`Cmd+R` 또는 시뮬레이터 선택 후 실행

---

## API 키 설정

### 1. OpenWeatherMap API 키 발급

1. [openweathermap.org](https://openweathermap.org) 가입
2. API Keys 탭에서 새 키 생성
3. 무료 플랜으로 기본 날씨 API 사용 가능

### 2. Secrets.xcconfig 생성

```bash
cp Secrets.xcconfig.template Secrets.xcconfig
```

### 3. 키 입력

`Secrets.xcconfig`를 열고 `YOUR_API_KEY_HERE`를 실제 키로 교체:

```
OPENWEATHER_API_KEY = your_actual_api_key_here
```

### 4. xcconfig 연결 (자동)

`Secrets.xcconfig`는 `project.yml`의 `configFiles`로 Debug/Release 양쪽 build
configuration에 이미 연결되어 있습니다. 별도 수동 설정이 필요 없습니다.
(직접 확인: Xcode > WeatherApp 타겟 > Info > Configurations)

> ⚠️ **주의**: `Secrets.xcconfig`는 `.gitignore`에 포함되어 있습니다.  
> 절대 커밋하지 마세요. API 키는 팀원별로 개별 설정해야 합니다.

---

## 테스트 실행

### 전체 테스트 (모듈별 실행)

```bash
# Core
cd Packages/Core && swift test

# Domain
cd Packages/Domain && swift test

# Networking
cd Packages/Networking && swift test

# Data
cd Packages/Data && swift test

# DesignSystem
cd Packages/DesignSystem && swift test

# FeatureSearch
cd Packages/FeatureSearch && swift test

# FeatureWeather
cd Packages/FeatureWeather && swift test
```

### Feature 모듈 단독 빌드 검증

```bash
# FeatureSearch 단독 빌드
cd Packages/FeatureSearch && swift build

# FeatureWeather 단독 빌드
cd Packages/FeatureWeather && swift build
```

### Domain 격리 검증

```bash
# Domain 소스에 import Data 또는 import Networking이 없어야 한다
grep -r "import Data\|import Networking" Packages/Domain/Sources/
# 결과: 출력 없음이어야 정상
```

### Python 스크립트 테스트

```bash
# 한국어 비율 계산 유틸리티 테스트
python3 scripts/korean_ratio.py -v
```

---

## 수동 QA 시나리오

앱 실행 후 아래 5개 시나리오를 순서대로 검증하세요.

| # | 시나리오 | 기대 결과 |
|---|---------|---------|
| 1 | 검색 탭에서 "Seoul" 입력 후 검색 버튼 탭 | "Seoul 날씨 불러오기 성공" 표시, 날씨 탭 자동 전환 |
| 2 | 날씨 탭에서 현재 날씨 확인 | 온도, 습도, 날씨 상태, 아이콘 정상 표시 |
| 3 | 날씨 탭에서 5일 예보 가로 스크롤 | 예보 카드가 최소 5개 이상 표시, 날짜/온도/아이콘 정상 |
| 4 | 검색 탭에서 존재하지 않는 도시명 "XXXXXXX" 입력 | "도시를 찾을 수 없습니다" 에러 메시지 표시 |
| 5 | 비행기 모드 활성화 후 검색 | 네트워크 오류 메시지 표시, 앱 크래시 없음 |

---

## 모듈별 문서

| 모듈 | 역할 | README |
|------|------|--------|
| [Core](Packages/Core/README.md) | 공통 유틸리티 (날짜·문자열) | ✅ |
| [Networking](Packages/Networking/README.md) | HTTP 클라이언트, API 엔드포인트 | ✅ |
| [Domain](Packages/Domain/README.md) | 비즈니스 로직, 엔터티, Value Object, Repository 프로토콜 | ✅ |
| [Data](Packages/Data/README.md) | Repository 구현체, DTO, Mapper | ✅ |
| [DesignSystem](Packages/DesignSystem/README.md) | UI 컴포넌트, 색상, 타이포그래피 | ✅ |
| [FeatureSearch](Packages/FeatureSearch/README.md) | 도시 검색 화면 | ✅ |
| [FeatureWeather](Packages/FeatureWeather/README.md) | 현재 날씨 + 5일 예보 화면 | ✅ |

---

## 설계 의도 및 트레이드오프

### 도메인 모델링: Value Object & 에러 계층 분리

이 프로젝트는 원시 타입(`String`·`Double`·`Int`) 대신 **Value Object**로 도메인을 모델링합니다.
목표는 "잘못된 상태를 표현 자체가 불가능하게(make illegal states unrepresentable)" 만드는 것입니다.

| Value Object | 대체한 원시값 | 생성자에서 강제하는 불변식 |
|---|---|---|
| `CityName` | `String` | 공백 제거 후 2자 이상 (실패 시 `throw DomainError.invalidCityName`) |
| `Temperature` | `Double` | 섭씨 단일 원천 + 화씨/반올림/표시 포맷을 한곳에 캡슐화 |
| `Humidity` | `Int` | 0~100% 범위 (실패 시 `throw DomainError.invalidHumidity`) |
| `WeatherCondition` | `String` × 2 | 항상 함께 다니는 `iconCode` + `description`를 하나로 묶음 |

덕분에 도시명 검증 규칙이 `String` 확장이나 ViewModel에 흩어지지 않고 `CityName` 한 곳에 모입니다.
UseCase의 검증은 곧 `CityName` 생성이며(`try CityName(raw)`), ViewModel의 버튼 활성화도 같은 규칙을 재사용합니다.

에러도 **계층별로 분리**했습니다. 인프라 세부사항(HTTP 상태코드·JSON 디코딩)이 도메인으로 새지 않도록:

| 에러 타입 | 위치 | 표현 범위 |
|---|---|---|
| `NetworkError` | Networking | 인프라 전용 — `unauthorized`·`notFound`·`server(statusCode:)`·`decodingFailed`·`missingAPIKey` |
| `DomainError` | Domain | 비즈니스 어휘 — `invalidCityName`·`cityNotFound`·`invalidHumidity`·`weatherUnavailable(reason:)` |

`WeatherRepositoryImpl`(Data)이 **anti-corruption 경계** 역할을 합니다.
`NetworkError`를 받아 `DomainError`로 번역(예: `notFound → cityNotFound`)하므로, **Domain 계층은 HTTP·JSON을 전혀 모릅니다.**
이전에는 `Core.WeatherError` 하나가 네트워크 상태코드와 도메인 개념을 뒤섞고 있었고, 이번에 제거했습니다.

### 왜 SPM 로컬 패키지인가?

| 방법 | 장점 | 단점 |
|------|------|------|
| **SPM 로컬 패키지 (채택)** | Xcode 통합, 설정 간단, 버전 관리 불필요 | 빌드 시간 증가 |
| 원격 SPM 패키지 | 독립 배포, 버전 관리 | 개발 중 버전 관리 번거로움 |
| Tuist/XcodeGen | 설정 재현성 | 학습 곡선, 외부 도구 의존 |

### 왜 수동 DI인가?

| 방법 | 장점 | 단점 |
|------|------|------|
| **수동 Composition Root (채택)** | 외부 의존 없음, 컴파일 타임 안전 | 보일러플레이트 |
| Swinject | 편리 | 외부 의존, 런타임 오류 가능 |
| Needle | 컴파일 타임 DI | 코드 생성 단계 필요 |

### 왜 Swift Testing인가?

| 방법 | 장점 | 단점 |
|------|------|------|
| **Swift Testing (채택)** | 매크로 기반 가독성, 병렬 실행, Swift 6 친화 | Xcode 16+ 필요 |
| XCTest | 레거시 호환 | 보일러플레이트 |
| Quick/Nimble | BDD 스타일 | 외부 의존 |

---

## 튜토리얼 단계

`docs/` 디렉터리에 단계별 구축 가이드가 있습니다.

| 파일 | 내용 |
|------|------|
| [step-01](docs/step-01.md) | 프로젝트 초기 설정 |
| [step-02](docs/step-02.md) | Core 모듈 구축 |
| [step-03](docs/step-03.md) | Networking 모듈 구축 |
| [step-04](docs/step-04.md) | Domain 모듈 구축 |
| [step-05](docs/step-05.md) | Data 모듈 구축 |
| [step-06](docs/step-06.md) | DesignSystem 모듈 구축 |
| [step-07](docs/step-07.md) | FeatureSearch 모듈 구축 |
| [step-08](docs/step-08.md) | FeatureWeather 모듈 구축 |
| [step-09](docs/step-09.md) | Composition Root & DI |
| [step-10](docs/step-10.md) | Swift Testing & QA 시나리오 |

---
