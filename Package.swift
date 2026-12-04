// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "memory-mapping",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(
            name: "Memory Mapping",
            targets: ["Memory Mapping"]
        )
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/kernel", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/apple-darwin",
            branch: "main"
        ),
        .package(
            url: "https://github.com/rule-codes/linux-kernel",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/memory", branch: "main", traits: ["Lock", "Map", "Shared"]),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
    ],
    targets: [
        .target(
            name: "Memory Mapping",
            dependencies: [
                .product(name: "Kernel", package: "kernel"),
                .product(name: "Memory", package: "memory"),
                .product(
                    name: "Memory Allocation",
                    package: "memory"
                ),
                .product(
                    name: "Darwin Memory Standard",
                    package: "apple-darwin",
                    condition: .when(platforms: [.macOS, .iOS, .tvOS, .watchOS, .visionOS])
                ),
                .product(
                    name: "Linux Kernel Memory Standard",
                    package: "linux-kernel",
                    condition: .when(platforms: [.linux])
                ),
                .product(name: "Cardinal", package: "cardinal", condition: .when(platforms: [.linux])),
            ]
        ),
        .testTarget(
            name: "Memory Mapping Tests",
            dependencies: [
                .target(name: "Memory Mapping"),
                .product(name: "Kernel Test Support", package: "kernel"),
                .product(name: "Memory", package: "memory"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    let ecosystem: [SwiftSetting] = [
        .strictMemorySafety(),
        .enableUpcomingFeature("ExistentialAny"),
        .enableUpcomingFeature("InternalImportsByDefault"),
        .enableUpcomingFeature("MemberImportVisibility"),
        .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
        .enableExperimentalFeature("Lifetimes"),
        .enableUpcomingFeature("InferIsolatedConformances"),
    ]

    let package: [SwiftSetting] = []

    target.swiftSettings = (target.swiftSettings ?? []) + ecosystem + package
}
