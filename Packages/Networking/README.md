# Networking 패키지

## 역할
HTTP 통신 추상화 레이어입니다. URLSession을 직접 사용하는 대신 테스트 가능한 프로토콜을 제공합니다.

## 구성 요소

### HTTPClientProtocol
```swift
public protocol HTTPClientProtocol: Sendable {
    func data(for request: URLRequest) async throws -> (Data, URLResponse)
}
```

### APIRequest
OpenWeatherMap API 요청을 값 타입으로 표현합니다. API 키를 `appid` 쿼리 파라미터로 자동 추가합니다.

### JSONDecoder+Extensions
`JSONDecoder.openWeatherMap` 정적 프로퍼티로 날씨 API에 최적화된 디코더를 제공합니다.

## 의존성
```
Networking → Core
```

## 설계 결정

### 프로토콜 기반 설계
`HTTPClientProtocol`을 프로토콜로 정의하여:
- 테스트에서 Mock HTTP 클라이언트로 교체 가능
- 실제 네트워크 없이 단위 테스트 수행 가능

### API 키 전달 방식
OpenWeatherMap Free Tier는 `appid` 쿼리 파라미터로 API 키를 받습니다.
헤더 기반 인증이 필요한 다른 API라면 `APIRequest`를 수정하세요.
