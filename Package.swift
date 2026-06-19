// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CleanFlow",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(name: "CleanFlow", targets: ["CleanFlow"])
    ],
    targets: [
        .executableTarget(
            name: "CleanFlow",
            path: "Sources/CleanFlow",
            swiftSettings: [
                .swiftLanguageMode(.v6),
                .enableUpcomingFeature("StrictConcurrency")
            ]
        )
    ]
)
