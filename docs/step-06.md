# Step 06 · DesignSystem 모듈

## 목표
앱 전반에서 사용되는 UI 컴포넌트, 색상, 타이포그래피, 아이콘을 담는 `DesignSystem` 모듈을 만든다.

## 설계 의도
- Feature 모듈들이 공통 UI를 재사용할 수 있도록 디자인 시스템을 독립 모듈로 분리한다.
- SwiftUI 기반으로 구현하며, UIKit 의존성을 최소화한다.
- 날씨 앱에 특화된 컴포넌트(온도 표시, 날씨 아이콘, 예보 카드)를 제공한다.

## 대안 및 트레이드오프
| 방법 | 장점 | 단점 |
|------|------|------|
| 독립 DesignSystem 모듈 (선택) | Feature 간 일관성, 재사용 | 모듈 의존성 추가 |
| App 타겟에 UI 컴포넌트 포함 | 설정 단순 | Feature 단독 빌드 불가 |
| SwiftUI + ViewModifier | 선언적, 조합 가능 | 복잡한 커스텀 어렵 |

## 주요 구성 요소
```swift
// 색상 토큰
public enum WeatherColors {
    public static let primary: Color
    public static let background: Color
    public static let cardBackground: Color
}

// 타이포그래피
public enum WeatherTypography {
    public static let temperature: Font       // 대형 온도 표시
    public static let cityName: Font          // 도시명
    public static let weatherDescription: Font
}

// 컴포넌트
public struct WeatherIconView: View {
    public let iconCode: String
    // SF Symbol 매핑으로 외부 이미지 의존 없이 구현
}

public struct TemperatureView: View {
    public let temperature: Double
    public let unit: TemperatureUnit
}

public struct ForecastCard: View {
    public let item: ForecastItem
}
```

## SF Symbol 날씨 아이콘 매핑 전략
OpenWeatherMap 아이콘 코드(01d, 02n 등)를 SF Symbol로 매핑하여 외부 이미지 없이 구현한다.

```swift
static func sfSymbol(for code: String) -> String {
    switch code {
    case "01d": return "sun.max.fill"
    case "01n": return "moon.fill"
    case "02d", "02n": return "cloud.sun.fill"
    // ...
    default: return "cloud.fill"
    }
}
```

## 완료 기준
- [ ] DesignSystem 모듈 Package.swift 생성
- [ ] 색상/타이포그래피 토큰 정의
- [ ] WeatherIconView, TemperatureView, ForecastCard 구현
- [ ] SwiftUI Preview 제공
