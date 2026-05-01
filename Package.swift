// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "WipeLock",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "WipeLockCore",
            targets: ["WipeLockCore"]
        ),
        .executable(
            name: "WipeLockPrototype",
            targets: ["WipeLockPrototype"]
        ),
        .executable(
            name: "WipeLockCoreHarness",
            targets: ["WipeLockCoreHarness"]
        )
    ],
    targets: [
        .target(
            name: "WipeLockCore",
            path: "Sources/CleanScreenCore"
        ),
        .executableTarget(
            name: "WipeLockPrototype",
            dependencies: ["WipeLockCore"],
            path: "Sources/CleanScreenPrototype"
        ),
        .executableTarget(
            name: "WipeLockCoreHarness",
            dependencies: ["WipeLockCore"],
            path: "Sources/CleanScreenCoreHarness"
        )
    ]
)
