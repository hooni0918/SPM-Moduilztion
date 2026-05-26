# Data

네트워크 응답(DTO)을 Domain Entity로 변환하는 책임을 지며, Domain 계층의 Repository 프로토콜 구현체를 제공하는 모듈입니다.

## 모듈 소개

`Data` 모듈은 외부 세계(네트워크)와 도메인 규칙 사이의 경계를 담당합니다. 서버에서 받은 JSON 구조를 그대로 나타내는 DTO(Data Transfer Object)를 Mapper를 통해 Domain Entity로 변환하고, `WeatherRepositoryImpl`을 통해 `Domain`이 선언한 Repository 프로토콜을 실제로 구현합니다.

전체 모듈 구조에서 **Domain과 Networking을 동시에 import하는 유일한 모듈**입니다. 이 경계 역할 덕분에 상위 Feature 모듈들은 네트워크 세부 사항을 전혀 알지 못해도 됩니다.

## 설계 의도

### DTO + Mapper 패턴

서버 응답 형태와 앱 내부 모델을 분리하기 위해 DTO와 Mapper를 명시적으로 분리했습니다.

- **DTO**는 `Codable`만 채택하며 서버 스펙을 그대로 반영합니다. 서버 응답 키 이름이 바뀌어도 DTO만 수정하면 됩니다.
- **Mapper**는 DTO → Domain Entity 변환 로직을 한 곳에 모아 테스트를 용이하게 합니다.
- Domain Entity는 `Codable`을 채택하지 않으므로 직렬화 세부 사항이 도메인 계층으로 누수되지 않습니다.

### 캐싱 제외 (Pure Network-to-Domain Mapping)

현재 구현에는 의도적으로 캐싱 레이어를 포함하지 않습니다.

- 캐싱 정책(TTL, 무효화 전략 등)은 비즈니스 규칙에 가깝기 때문에, 필요 시 Domain 또는 별도 Cache 모듈에서 결정하도록 합니다.
- Data 모듈의 단일 책임을 "네트워크 데이터 → Domain 변환"으로 명확히 유지합니다.

### 의존성 단방향 유지

```
Networking  →  Data  →  Domain
```

Data는 Domain을 알지만, Domain은 Data를 모릅니다. Feature 모듈은 Domain 프로토콜만 바라봅니다.

## 대안 및 트레이드오프

| 방식 | 장점 | 단점 | 선택 여부 |
|---|---|---|---|
| **DTO + Mapper** (현재) | 서버 스펙 변경 격리, 매핑 로직 테스트 용이 | 보일러플레이트 증가 | 선택 |
| Domain Entity Decodable 직접 채택 | 파일 수 감소, 단순함 | 서버 키 변경 시 Domain 수정 필요, 관심사 혼재 | 미선택 |
| Repository + DataSource 분리 | Remote/Local 소스 교체 용이 | 현 규모에서 과도한 추상화 | 미선택 (캐싱 도입 시 재검토) |

## 주요 타입

| 타입 | 역할 |
|---|---|
| `CurrentWeatherDTO` | 현재 날씨 API 응답을 나타내는 Codable DTO |
| `ForecastDTO` | 5일 예보 API 응답 최상위 DTO |
| `ForecastItemDTO` | 예보 목록의 개별 항목 DTO |
| `WeatherMapper` | DTO → Domain Entity 변환 정적 메서드 모음 |
| `WeatherRepositoryImpl` | `WeatherRepository` 프로토콜 구현체 |

## 의존성

```
Core
Domain
Networking
```

Data는 이 세 모듈만 import합니다. App 타겟이나 Feature 모듈을 절대 참조하지 않습니다.

## 테스트 실행

```bash
swift test --filter DataTests
```
