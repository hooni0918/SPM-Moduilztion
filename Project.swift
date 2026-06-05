import ProjectDescription

// MARK: - 공통 상수

private let bundlePrefix = "com.hooni"
private let iOSDeployment: DeploymentTargets = .iOS("17.0")

/// Swift 6 언어 모드 + 버전. SPM의 `.swiftLanguageMode(.v6)`에 대응한다.
private let baseSettings: SettingsDictionary = [
    "SWIFT_VERSION": "6.0",
    "MARKETING_VERSION": "1.0.0",
    "CURRENT_PROJECT_VERSION": "1",
    "CODE_SIGN_STYLE": "Automatic",
]

// MARK: - 모듈 정의

/// 기존 SPM 패키지 하나에 대응하는 프레임워크 모듈 + 테스트 타깃을 생성한다.
/// 소스는 기존 `Packages/<name>/Sources`·`Tests`를 그대로 가리켜 중복을 만들지 않는다.
private func module(
    _ name: String,
    dependencies: [TargetDependency] = [],
    testDependencies: [TargetDependency] = []
) -> [Target] {
    [
        .target(
            name: name,
            destinations: .iOS,
            product: .framework,
            bundleId: "\(bundlePrefix).\(name)",
            deploymentTargets: iOSDeployment,
            infoPlist: .default,
            sources: ["Packages/\(name)/Sources/\(name)/**"],
            dependencies: dependencies,
            settings: .settings(base: baseSettings)
        ),
        .target(
            name: "\(name)Tests",
            destinations: .iOS,
            product: .unitTests,
            bundleId: "\(bundlePrefix).\(name)Tests",
            deploymentTargets: iOSDeployment,
            infoPlist: .default,
            sources: ["Packages/\(name)/Tests/\(name)Tests/**"],
            dependencies: [.target(name: name)] + testDependencies,
            settings: .settings(base: baseSettings)
        ),
    ]
}

// MARK: - 모듈 그래프 (SPM Package.swift와 1:1 대응)

private let modules: [Target] =
    module("Core")
    + module("Networking", dependencies: [.target(name: "Core")])
    + module("Domain", dependencies: [.target(name: "Core")])
    + module("Data", dependencies: [
        .target(name: "Core"),
        .target(name: "Domain"),
        .target(name: "Networking"),
    ], testDependencies: [
        .target(name: "Core"),
        .target(name: "Domain"),
    ])
    + module("DesignSystem", dependencies: [.target(name: "Core")])
    + module("FeatureWeather", dependencies: [
        .target(name: "Core"),
        .target(name: "Domain"),
        .target(name: "DesignSystem"),
    ], testDependencies: [
        .target(name: "Core"),
        .target(name: "Domain"),
    ])
    + module("FeatureSearch", dependencies: [
        .target(name: "Core"),
        .target(name: "Domain"),
        .target(name: "DesignSystem"),
    ], testDependencies: [
        .target(name: "Core"),
        .target(name: "Domain"),
    ])

// MARK: - App 타깃

private let appTarget: Target = .target(
    name: "WeatherApp",
    destinations: .iOS,
    product: .app,
    bundleId: "\(bundlePrefix).WeatherApp",
    deploymentTargets: iOSDeployment,
    // 기존 Info.plist를 그대로 사용 (OPENWEATHER_API_KEY 주입 포함)
    infoPlist: .file(path: "WeatherApp/Info.plist"),
    sources: ["WeatherApp/**"],
    dependencies: [
        .target(name: "Core"),
        .target(name: "Networking"),
        .target(name: "Domain"),
        .target(name: "Data"),
        .target(name: "DesignSystem"),
        .target(name: "FeatureSearch"),
        .target(name: "FeatureWeather"),
    ],
    settings: .settings(
        base: baseSettings.merging([
            "TARGETED_DEVICE_FAMILY": "1",
        ]) { _, new in new },
        // Secrets.xcconfig로 API 키 주입 (XcodeGen configFiles와 동일)
        // 최초 1회: cp Secrets.xcconfig.template Secrets.xcconfig
        configurations: [
            .debug(name: "Debug", xcconfig: "Secrets.xcconfig"),
            .release(name: "Release", xcconfig: "Secrets.xcconfig"),
        ]
    )
)

// MARK: - Project

let project = Project(
    name: "WeatherApp",
    organizationName: "hooni",
    settings: .settings(base: baseSettings),
    targets: [appTarget] + modules
)
