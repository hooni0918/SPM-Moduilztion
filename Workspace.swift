import ProjectDescription

// 멀티프로젝트 워크스페이스.
// 앱과 7개 모듈이 각자 독립 .xcodeproj로 생성된다.
// 여러 모듈이 모인 레이어(Foundation, Features)만 폴더로 묶고,
// 단일 모듈(Domain, Data, DesignSystem)은 Modules 바로 아래에 둔다.
let workspace = Workspace(
    name: "WeatherApp",
    projects: [
        "WeatherApp",
        "Modules/Foundation/Core",
        "Modules/Foundation/Networking",
        "Modules/Domain",
        "Modules/Data",
        "Modules/DesignSystem",
        "Modules/Features/FeatureWeather",
        "Modules/Features/FeatureSearch",
    ]
)
