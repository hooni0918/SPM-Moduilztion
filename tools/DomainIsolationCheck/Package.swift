// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "DomainIsolationCheck",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "DomainIsolationCheck", targets: ["DomainIsolationCheck"])
    ],
    targets: [
        .target(
            name: "DomainIsolationCheck",
            path: "Sources/DomainIsolationCheck"
        ),
        .testTarget(
            name: "DomainIsolationCheckTests",
            dependencies: ["DomainIsolationCheck"],
            path: "Tests/DomainIsolationCheckTests",
            resources: [
                .copy("Fixtures")
            ]
        )
    ]
)
