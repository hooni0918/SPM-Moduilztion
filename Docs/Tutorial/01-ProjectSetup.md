# Step 01: 프로젝트 초기 설정

## 목표
- Xcode에서 새 iOS App 프로젝트 생성
- Packages/ 디렉토리 구조 계획
- API 키를 안전하게 관리하는 방법 설정

## 1-1. Xcode 프로젝트 생성

1. Xcode를 열고 **File → New → Project** 선택
2. **iOS → App** 템플릿 선택
3. 설정:
   - **Product Name**: WeatherApp
   - **Team**: 본인 팀 선택
   - **Organization Identifier**: com.yourname
   - **Interface**: SwiftUI
   - **Language**: Swift
   - **Minimum Deployments**: iOS 17.0
4. 저장 위치: 프로젝트 루트 디렉토리의 `WeatherApp/` 폴더

## 1-2. Packages/ 디렉토리 생성

터미널에서:
```bash
mkdir -p Packages/{Core,Networking,Domain,Data,DesignSystem,FeatureSearch,FeatureWeather}
```

## 1-3. API 키 안전하게 설정하기

### 왜 .xcconfig인가?
- `.env` 파일처럼 환경별 설정을 분리
- 빌드 설정에 직접 API 키를 하드코딩하는 것보다 안전
- `.gitignore`로 Git 추적에서 제외하여 공개 저장소에 노출 방지

### 설정 방법

1. **Secrets.xcconfig 생성**:
```bash
# WeatherApp/ 디렉토리에서:
cp Secrets.xcconfig.example Secrets.xcconfig
# 파일을 열고 실제 API 키 입력
```

2. **Info.plist에 키 등록** (`OPENWEATHERMAP_API_KEY`):
```xml
<key>OPENWEATHERMAP_API_KEY</key>
<string>$(OPENWEATHERMAP_API_KEY)</string>
```

3. **코드에서 읽기**:
```swift
let apiKey = Bundle.main.object(forInfoDictionaryKey: "OPENWEATHERMAP_API_KEY") as? String ?? ""
```

4. **.gitignore에 추가**:
```
Secrets.xcconfig
```

## 배운 내용
- Xcode 프로젝트 + 로컬 SPM 패키지 구조
- xcconfig를 통한 환경 변수 관리
- API 키를 Git 히스토리에서 보호하는 방법
