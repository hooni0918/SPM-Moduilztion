# DesignSystem 패키지

## 역할
앱 전반에서 사용하는 UI 컴포넌트와 디자인 토큰을 제공합니다.

## 구성 요소

### 색상 토큰
```swift
Color.weatherPrimary   // 주 배경색 (파란색)
Color.weatherSecondary // 보조 배경색
Color.weatherCard      // 카드 배경 (반투명)
Color.weatherText      // 텍스트색 (흰색)
Color.weatherSubtext   // 서브 텍스트색 (반투명 흰색)
```

### 타이포그래피
```swift
Font.temperatureLarge  // 대형 온도 표시 (72pt thin)
Font.temperatureMedium // 중형 온도 표시 (36pt light)
Font.weatherDescription // 날씨 설명 (17pt)
Font.forecastDate      // 예보 날짜 (15pt medium)
```

### 컴포넌트
- `WeatherCard<Content>`: 범용 카드 컨테이너 (`@ViewBuilder` 기반)
- `LoadingView`: 로딩 상태 표시
- `ErrorView`: 에러 메시지 + 재시도 버튼

## 의존성
```
DesignSystem → Core
```

## 설계 결정

### Color Extension vs struct
`Color` 확장으로 색상 토큰을 정의하면 SwiftUI의 기존 API처럼 자연스럽게 사용할 수 있습니다.
별도 `AppColors` struct를 만들면 타입 안전성이 높아지지만 사용 시 verbose해집니다.
