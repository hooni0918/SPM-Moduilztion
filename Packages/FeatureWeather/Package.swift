// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FeatureWeather",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "FeatureWeather", targets: ["FeatureWeather"]),
    ],
    dependencies: [
        .package(path: "../Core"),
        .package(path: "../Domain"),
        .package(path: "../DesignSystem"),
    ],
    targets: [
        .target(
            name: "FeatureWeather",
            dependencies: ["Core", "Domain", "DesignSystem"],
            path: "Sources/FeatureWeather",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
        .testTarget(
            name: "FeatureWeatherTests",
            dependencies: ["FeatureWeather", "Core", "Domain"],
            path: "Tests/FeatureWeatherTests",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
    ]
)
