import ProjectDescription
import ProjectDescriptionHelpers

let project = Project.module(
    name: "Data",
    dependencies: [
        .module("Core"),
        .module("Domain"),
        .module("Networking"),
    ],
    testDependencies: [
        .module("Core"),
        .module("Domain"),
    ]
)
