# FeatureWeather 패키지

## 역할
날씨 상세 정보 표시 기능을 담당하는 독립적인 프레젠테이션 모듈입니다.

## 구성 요소

### WeatherViewModel
상태 머신(State Machine) 패턴으로 UI 상태를 관리합니다:
```swift
enum ViewState {
    case idle
    case loading
    case loaded(CurrentWeather, [ForecastDay])
    case error(String)
}
```

### WeatherView
SwiftUI로 구현된 날씨 상세 화면:
- 현재 기온 (대형 표시)
- 날씨 설명 및 체감 온도
- 최고/최저 기온
- 5일 예보 목록

## 의존성
```
FeatureWeather → Core, Domain, DesignSystem
```

## 설계 결정

### ViewState enum
Boolean 플래그 조합 대신 상태 열거형을 사용하여:
- 불가능한 상태 조합 방지 (예: isLoading=true이면서 error도 있는 상태)
- switch 문에서 모든 케이스 처리 강제
