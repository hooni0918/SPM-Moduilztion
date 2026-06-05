import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "WeatherApp",
    organizationName: "hooni",
    settings: .settings(base: baseSettings),
    targets: [
        .target(
            name: "WeatherApp",
            destinations: .iOS,
            product: .app,
            bundleId: "\(bundlePrefix).WeatherApp",
            deploymentTargets: iOSDeployment,
            // 기존 Info.plist 그대로 사용 (OPENWEATHER_API_KEY 주입 포함)
            infoPlist: .file(path: "Info.plist"),
            sources: ["Sources/**"],
            dependencies: [
                .module("Core"),
                .module("Networking"),
                .module("Domain"),
                .module("Data"),
                .module("DesignSystem"),
                .module("FeatureSearch"),
                .module("FeatureWeather"),
            ],
            settings: .settings(
                base: baseSettings.merging([
                    "TARGETED_DEVICE_FAMILY": "1",
                ]) { _, new in new },
                // Secrets.xcconfig로 API 키 주입 (루트에 위치, .gitignore 대상)
                // 최초 1회: cp Secrets.xcconfig.template Secrets.xcconfig
                configurations: [
                    .debug(name: "Debug", xcconfig: .relativeToRoot("Secrets.xcconfig")),
                    .release(name: "Release", xcconfig: .relativeToRoot("Secrets.xcconfig")),
                ]
            )
        ),
    ]
)
