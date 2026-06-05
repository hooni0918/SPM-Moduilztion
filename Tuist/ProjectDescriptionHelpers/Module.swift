import ProjectDescription

// MARK: - 공통 상수

public let bundlePrefix = "com.hooni"
public let iOSDeployment: DeploymentTargets = .iOS("17.0")

/// Swift 6 언어 모드 + 버전. 기존 SPM의 `.swiftLanguageMode(.v6)`에 대응한다.
public let baseSettings: SettingsDictionary = [
    "SWIFT_VERSION": "6.0",
    "MARKETING_VERSION": "1.0.0",
    "CURRENT_PROJECT_VERSION": "1",
    "CODE_SIGN_STYLE": "Automatic",
]

// MARK: - 모듈 프로젝트 팩토리

public extension Project {
    /// 프레임워크 모듈 1개 + 그에 대응하는 단위 테스트 타깃을 가진 독립 Project를 만든다.
    /// 각 모듈이 자신의 `.xcodeproj`(워크스페이스에서 파란 프로젝트)로 분리된다.
    ///
    /// - Parameters:
    ///   - name: 모듈 이름 (= 프레임워크 product 이름). `Modules/<name>/` 디렉터리 안에서 호출된다.
    ///   - dependencies: 이 모듈이 의존하는 다른 모듈들. `.module("Core")` 형태로 전달.
    ///   - testDependencies: 테스트 타깃에서 추가로 필요한 모듈들.
    static func module(
        name: String,
        dependencies: [TargetDependency] = [],
        testDependencies: [TargetDependency] = []
    ) -> Project {
        Project(
            name: name,
            organizationName: "hooni",
            settings: .settings(base: baseSettings),
            targets: [
                .target(
                    name: name,
                    destinations: .iOS,
                    // SPM .library(기본 static)와 동일하게 정적 링크
                    product: .staticFramework,
                    bundleId: "\(bundlePrefix).\(name)",
                    deploymentTargets: iOSDeployment,
                    infoPlist: .default,
                    sources: ["Sources/**"],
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
                    sources: ["Tests/**"],
                    dependencies: [.target(name: name)] + testDependencies,
                    settings: .settings(base: baseSettings)
                ),
            ]
        )
    }
}

// MARK: - 모듈 경로 (레이어별 폴더)

/// 모듈 이름 → 레포 루트 기준 디렉터리 경로.
/// 워크스페이스 네비게이터를 의존성 레이어대로 그룹핑하기 위해 폴더를 나눈다.
public let modulePaths: [String: String] = [
    // 여러 모듈이 모인 레이어만 폴더로 묶고, 단일 모듈은 Modules 바로 아래에 둔다.
    "Core": "Modules/Foundation/Core",
    "Networking": "Modules/Foundation/Networking",
    "Domain": "Modules/Domain",
    "Data": "Modules/Data",
    "DesignSystem": "Modules/DesignSystem",
    "FeatureWeather": "Modules/Features/FeatureWeather",
    "FeatureSearch": "Modules/Features/FeatureSearch",
]

// MARK: - 모듈 간 의존성 헬퍼

public extension TargetDependency {
    /// 다른 모듈 프로젝트의 프레임워크 타깃에 대한 의존성.
    /// 멀티프로젝트 워크스페이스이므로 프로젝트 경로(레이어 폴더 포함)로 참조한다.
    static func module(_ name: String) -> TargetDependency {
        .project(target: name, path: .relativeToRoot(modulePaths[name] ?? "Modules/\(name)"))
    }
}
