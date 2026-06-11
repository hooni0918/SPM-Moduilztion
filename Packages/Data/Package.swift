// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Data",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "Data", targets: ["Data"]),
    ],
    dependencies: [
        .package(path: "../Domain"),
        .package(path: "../Networking"),
    ],
    targets: [
        .target(
            name: "Data",
            dependencies: ["Domain", "Networking"],
            path: "Sources/Data",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
        .testTarget(
            name: "DataTests",
            dependencies: ["Data", "Domain", "Networking"],
            path: "Tests/DataTests",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        ),
    ]
)
