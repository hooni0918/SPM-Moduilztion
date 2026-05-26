# SPM 날씨 앱 튜토리얼

이 튜토리얼은 빈 Xcode 프로젝트에서 시작해 SPM 모듈화된 날씨 앱을 완성하는 단계별 가이드입니다.

## 학습 목표
1. Swift Package Manager 로컬 패키지로 레이어 분리하기
2. Clean Architecture의 의존성 방향 규칙 이해하기
3. 의존성 역전 원칙(DIP)으로 테스트 가능한 코드 작성하기
4. Composition Root를 통한 수동 의존성 주입(DI) 구현하기

## 단계 목록

| 단계 | 제목 | 주요 내용 |
|------|------|----------|
| Step 01 | 프로젝트 초기 설정 | Xcode 프로젝트 생성, API 키 설정 |
| Step 02 | Core 패키지 | 공통 에러 타입, 로거 |
| Step 03 | Networking 패키지 | HTTP 클라이언트, APIRequest |
| Step 04 | Domain 패키지 | 엔티티, Repository 프로토콜, UseCase |
| Step 05 | Data 패키지 | DTO, 매퍼, Repository 구현체 |
| Step 06 | DesignSystem 패키지 | 색상 토큰, 타이포그래피, 공통 컴포넌트 |
| Step 07 | FeatureSearch 패키지 | 도시 검색 화면 |
| Step 08 | FeatureWeather 패키지 | 날씨 표시 화면 |
| Step 09 | Composition Root | 앱 진입점에서 DI 조립 |
| Step 10 | 테스트 작성 | Swift Testing으로 유닛 테스트 |

## 필요한 준비물
- Xcode 16+
- Swift 6+
- OpenWeatherMap 무료 API 키 ([가입하기](https://openweathermap.org/appid))
