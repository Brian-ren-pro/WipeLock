// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "CleanScreen",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "CleanScreenCore",
            targets: ["CleanScreenCore"]
        ),
        .executable(
            name: "CleanScreenPrototype",
            targets: ["CleanScreenPrototype"]
        ),
        .executable(
            name: "CleanScreenCoreHarness",
            targets: ["CleanScreenCoreHarness"]
        )
    ],
    targets: [
        .target(
            name: "CleanScreenCore"
        ),
        .executableTarget(
            name: "CleanScreenPrototype",
            dependencies: ["CleanScreenCore"]
        ),
        .executableTarget(
            name: "CleanScreenCoreHarness",
            dependencies: ["CleanScreenCore"]
        )
    ]
)
