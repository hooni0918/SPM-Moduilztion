# SPM 날씨 앱 - Clean Architecture + SPM 모듈화 학습 프로젝트

iOS SwiftUI 날씨 앱을 통해 **SPM 로컬 패키지**와 **Clean Architecture**를 학습하는 프로젝트입니다.  
OpenWeatherMap Free Tier API를 사용하며, 외부 라이브러리 없이 순수 Swift로 구현합니다.

## 아키텍처 개요

```
┌─────────────────────────────────────────────────────────┐
│                      WeatherApp (Xcode)                 │
│                    Composition Root (DI)                │
└───────────────────────┬────────────────────────────────┘
                        │ uses
              ┌─────────┴──────────┐
              │   Presentation     │
              ├────────────────────┤
    FeatureSearch          FeatureWeather
         │                      │
         └──────────┬───────────┘
                    │ depends on
              ┌─────┴──────┐
              │   Domain   │ ← 의존성 역전(DIP)의 핵심
              │  (순수 규칙) │
              └─────┬──────┘
                    │ implemented by
              ┌─────┴──────┐
              │    Data    │
              │  (외부 구현) │
              └─────┬──────┘
                    │ uses
              ┌─────┴──────┐
              │ Networking │
              └─────┬──────┘
                    │ uses
              ┌─────┴──────┐
              │    Core    │
              │ (공유 유틸리티)│
              └────────────┘

          DesignSystem ─────────────────► Feature*
          (UI 컴포넌트)
```

## 모듈 구조

| 모듈 | 레이어 | 의존성 | 역할 |
|------|--------|--------|------|
| `Core` | 공통 인프라 | 없음 | 에러 타입, 로거 등 공통 유틸리티 |
| `Networking` | 인프라 | Core | HTTP 클라이언트, API 요청 추상화 |
| `Domain` | 도메인 | Core | 엔티티, Repository 프로토콜, UseCase |
| `Data` | 데이터 | Core, Networking, Domain | DTO, Repository 구현체, 매퍼 |
| `DesignSystem` | 프레젠테이션 | Core | 공통 UI 컴포넌트, 색상, 타이포그래피 |
| `FeatureSearch` | 프레젠테이션 | Core, Domain, DesignSystem | 도시 검색 기능 |
| `FeatureWeather` | 프레젠테이션 | Core, Domain, DesignSystem | 날씨 표시 기능 |

## 시작하기

### 1. 저장소 클론

```bash
git clone <repo-url>
cd SPM-Moduilztion
```

### 2. API 키 설정

1. [OpenWeatherMap](https://openweathermap.org/api)에서 무료 계정 생성 및 API 키 발급
2. `WeatherApp/Secrets.xcconfig.example`을 복사:
```bash
cp WeatherApp/Secrets.xcconfig.example WeatherApp/Secrets.xcconfig
```
3. `WeatherApp/Secrets.xcconfig`를 열고 API 키 입력:
```
OPENWEATHERMAP_API_KEY = 여기에_실제_API_키_입력
```

> `Secrets.xcconfig`는 `.gitignore`에 포함되어 있어 Git에 커밋되지 않습니다.

### 3. Xcode에서 열기

```bash
open WeatherApp/WeatherApp.xcodeproj
```

또는 Xcode에서 `WeatherApp/WeatherApp.xcodeproj`를 직접 열기

### 4. 빌드 및 실행

Xcode에서 `Command+R`로 실행 (시뮬레이터 또는 실기기)

## 테스트 실행

### 개별 패키지 테스트

```bash
# Data 패키지 테스트 (CityResponseDTO 포함)
cd Packages/Data && swift test

# Domain 패키지 테스트
cd Packages/Domain && swift test

# 전체 패키지 빌드 확인
cd Packages/Core && swift build
cd Packages/Networking && swift build
```

## Clean Architecture 핵심 원칙

### 의존성 방향 규칙
- **Domain은 Data를 import해서는 안 됩니다** (빌드 레벨에서 강제)
- 의존성은 항상 안쪽(Domain)을 향합니다
- 바깥쪽(Data, Feature*)은 안쪽(Domain)의 프로토콜을 구현합니다

### Composition Root (수동 DI)
- `WeatherAppApp.swift`가 유일한 Composition Root입니다
- 모든 구현체 생성과 의존성 주입은 여기서 이루어집니다
- 제3자 DI 프레임워크를 사용하지 않아 명확하고 디버깅이 쉽습니다

## 학습 자료

- [모듈별 README](Packages/) - 각 모듈의 설계 결정과 트레이드오프
- [단계별 튜토리얼](Docs/Tutorial/) - 프로젝트를 처음부터 따라 만드는 가이드

## 사용된 API

| 엔드포인트 | 용도 |
|-----------|------|
| `GET /geo/1.0/direct` | 도시명으로 좌표 검색 |
| `GET /data/2.5/weather` | 현재 날씨 조회 |
| `GET /data/2.5/forecast` | 5일 예보 조회 |

## 기능 목록

- [x] 도시 이름으로 검색
- [x] 현재 날씨 표시 (온도, 날씨 상태, 아이콘)
- [x] 5일 예보 표시
- [x] 에러 상태 처리 (네트워크, API 키 없음, 파싱 오류)
- [x] API 키 미설정 시 안내 화면

## 기술 스택

- Swift 6 + SwiftUI
- iOS 17+
- Swift Package Manager (로컬 패키지)
- Swift Testing Framework
- OpenWeatherMap Free Tier API
- 외부 라이브러리 없음
