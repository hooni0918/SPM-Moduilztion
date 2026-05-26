// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "FeatureSearch",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "FeatureSearch", targets: ["FeatureSearch"]),
    ],
    dependencies: [
        .package(path: "../Core"),
        .package(path: "../Domain"),
        .package(path: "../DesignSystem"),
    ],
    targets: [
        .target(
            name: "FeatureSearch",
            dependencies: ["Core", "Domain", "DesignSystem"],
            path: "Sources/FeatureSearch"
        ),
        .testTarget(
            name: "FeatureSearchTests",
            dependencies: ["FeatureSearch"],
            path: "Tests/FeatureSearchTests"
        ),
    ]
)
