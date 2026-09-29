// swift-tools-version: 5.9
/**
 * Created by 11hopem (11 Hopem Software Ltd. Şti.)
 * Copyright (c) 2026 11hopem. All rights reserved.
 * Licensed under 11 Hopem Software Proprietary License.
 */

import PackageDescription

let package = Package(
    name: "AvukatAjandasi",
    defaultLocalization: "tr",
    platforms: [
        .iOS(.v17),
        .macOS(.v14)
    ],
    products: [
        .library(
            name: "AvukatAjandasi",
            targets: ["AvukatAjandasi"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "AvukatAjandasi",
            dependencies: [],
            path: "Sources/AvukatAjandasi",
            resources: [
                .process("GoogleService-Info.plist"),
                .process("Assets.xcassets")
            ]
        ),
        .testTarget(
            name: "AvukatAjandasiTests",
            dependencies: ["AvukatAjandasi"],
            path: "Tests/AvukatAjandasiTests"
        ),
    ]
)
