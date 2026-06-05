import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    name: "FeatureSearch",
    dependencies: [
        .module("Core"),
        .module("Domain"),
        .module("DesignSystem"),
    ],
    testDependencies: [
        .module("Core"),
        .module("Domain"),
    ]
)
