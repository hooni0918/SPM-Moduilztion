# Data 패키지

## 역할
OpenWeatherMap API 응답을 받아 Domain 엔티티로 변환하는 데이터 레이어입니다.

## 구성 요소

### DTOs (Data Transfer Objects)
- `CityResponseDTO` (`[CityItemDTO]`): 도시 검색 API 응답
- `CurrentWeatherResponseDTO`: 현재 날씨 API 응답
- `ForecastResponseDTO`: 5일 예보 API 응답

### Mappers
- `CityMapper`: `CityResponseDTO` → `[Domain.City]`
- `WeatherMapper`: 날씨 DTO → Domain 엔티티

### Repositories
- `WeatherRepositoryImpl`: `WeatherRepository` 프로토콜 구현체

## 의존성
```
Data → Domain (Repository 프로토콜 구현)
Data → Networking (HTTP 클라이언트)
Data → Core (AppError)
```

## 설계 결정

### DTO가 Domain 엔티티와 분리된 이유
API 응답 구조(DTO)와 비즈니스 로직에서 사용하는 모델(Entity)을 분리함으로써:
- API 스펙이 변경되어도 Domain 레이어에 영향 없음
- 테스트 시 DTO 디코딩과 비즈니스 로직을 독립적으로 검증 가능

### CodingKeys 매핑
OpenWeatherMap API는 snake_case를 사용하므로 (`feels_like`, `temp_min`),  
Swift의 camelCase 프로퍼티명과 매핑하기 위해 `CodingKeys`를 명시합니다.

## 테스트
```bash
swift test
```
핵심 테스트: `CityResponseDTOTests` - Seoul JSON 디코딩 검증
