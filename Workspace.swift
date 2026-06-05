import ProjectDescription

// 멀티프로젝트 워크스페이스.
// 앱과 7개 모듈이 각자 독립 .xcodeproj로 생성되고,
// 모듈은 의존성 레이어(Foundation/Domain/Data/Design/Features)별 폴더로 그룹핑된다.
let workspace = Workspace(
    name: "WeatherApp",
    projects: [
        "WeatherApp",
        "Modules/Foundation/Core",
        "Modules/Foundation/Networking",
        "Modules/Domain/Domain",
        "Modules/Data/Data",
        "Modules/Design/DesignSystem",
        "Modules/Features/FeatureWeather",
        "Modules/Features/FeatureSearch",
    ]
)
