// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "WiserOne",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "WiserOneCore",
            targets: ["WiserOneCore"]
        ),
        .executable(
            name: "WiserOne",
            targets: ["WiserOne"]
        ),
    ],
    dependencies: [
        .package(url: "https://github.com/sebastienrousseau/SwiftCore.git", from: "0.0.4"),
    ],
    targets: [
        .target(
            name: "WiserOneCore",
            dependencies: [.product(name: "SwiftCore", package: "SwiftCore")],
            path: "sources/core"
        ),
        .executableTarget(
            name: "WiserOne",
            dependencies: ["WiserOneCore"],
            path: "sources",
            exclude: ["core"],
            resources: [
                .copy("assets.xcassets"),
                .process("resources")
            ]
        ),
        .testTarget(
            name: "WiserOneCoreTests",
            dependencies: ["WiserOneCore"],
            path: "tests/core-tests"
        ),
        .testTarget(
            name: "WiserOneUITests",
            dependencies: ["WiserOne"],
            path: "tests/ui-tests"
        )
    ],
    swiftLanguageModes: [.v5]
)
