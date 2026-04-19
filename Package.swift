// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "VastBar",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "VastBar", targets: ["VastBar"])
    ],
    targets: [
        .target(
            name: "VastBarKit"
        ),
        .executableTarget(
            name: "VastBar",
            dependencies: ["VastBarKit"]
        ),
        .testTarget(
            name: "VastBarKitTests",
            dependencies: ["VastBarKit"],
            resources: [
                .process("Fixtures")
            ]
        )
    ]
)
