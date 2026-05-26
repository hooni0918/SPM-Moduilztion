# Step 10 · Swift Testing & QA 시나리오

## 목표
각 모듈에 Swift Testing 기반 테스트를 작성하고, 5개 수동 QA 시나리오를 검증한다.

## 설계 의도
- Swift Testing(`import Testing`)을 사용한다. XCTest는 사용하지 않는다.
- 각 모듈마다 최소 2쌍의 happy path + failure path 테스트를 작성한다.
- Mock 객체는 각 모듈의 테스트 타겟 내에서만 사용한다.

## Swift Testing vs XCTest 트레이드오프
| 방법 | 장점 | 단점 |
|------|------|------|
| Swift Testing (선택) | 매크로 기반 가독성, 병렬 실행, Swift 6 친화 | Xcode 16+ 필요 |
| XCTest | 레거시 호환, 풍부한 생태계 | 보일러플레이트, 느린 진화 |
| Quick/Nimble | BDD 스타일 | 외부 의존 |

## 테스트 패턴 예시
```swift
import Testing
@testable import Domain

@Suite("FetchCurrentWeatherUseCase")
struct FetchCurrentWeatherUseCaseTests {
    
    @Test("happy: 유효한 도시명으로 현재 날씨를 가져온다")
    func fetchWeather_withValidCity_returnsWeather() async throws {
        let mockRepo = MockWeatherRepository(result: .success(.stub()))
        let useCase = FetchCurrentWeatherUseCase(repository: mockRepo)
        
        let weather = try await useCase.execute(city: "Seoul")
        
        #expect(weather.cityName == "Seoul")
        #expect(weather.temperature > -100)
    }
    
    @Test("failure: 빈 도시명으로 요청하면 에러가 발생한다")
    func fetchWeather_withEmptyCity_throwsError() async {
        let mockRepo = MockWeatherRepository(result: .failure(WeatherError.invalidCity))
        let useCase = FetchCurrentWeatherUseCase(repository: mockRepo)
        
        await #expect(throws: WeatherError.self) {
            _ = try await useCase.execute(city: "")
        }
    }
}
```

## 5개 수동 QA 시나리오
| 번호 | 시나리오 | 기대 결과 |
|------|----------|-----------|
| QA-01 | 도시 검색 → 선택 | 검색창에 "Seoul" 입력 후 결과 탭 시 날씨 화면으로 이동 |
| QA-02 | 현재 날씨 표시 | 온도(°C), 날씨 설명, 아이콘, 습도 정상 표시 |
| QA-03 | 5일 예보 표시 | 5개의 예보 카드(날짜, 최저/최고 기온, 아이콘) 정상 표시 |
| QA-04 | 잘못된 도시명 에러 | "xyzabc123" 검색 시 "도시를 찾을 수 없습니다" 에러 메시지 표시 |
| QA-05 | 네트워크 에러 | 오프라인 상태에서 "네트워크 오류가 발생했습니다" 메시지 표시 |

## 완료 기준
- [ ] 모든 모듈 `swift test` green
- [ ] 5개 QA 시나리오 수동 통과
- [ ] Domain 모듈 소스에 `import Data`, `import Networking` 없음 확인
- [ ] FeatureSearch, FeatureWeather 단독 `swift build` 성공
