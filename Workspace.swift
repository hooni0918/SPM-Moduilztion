import ProjectDescription

// 멀티프로젝트 워크스페이스.
// 앱과 7개 모듈이 각자 독립 .xcodeproj로 생성되어, 워크스페이스에서
// 파란 프로젝트로 분리되어 나타난다.
let workspace = Workspace(
    name: "WeatherApp",
    projects: [
        "WeatherApp",
        "Modules/Core",
        "Modules/Networking",
        "Modules/Domain",
        "Modules/Data",
        "Modules/DesignSystem",
        "Modules/FeatureWeather",
        "Modules/FeatureSearch",
    ]
)
