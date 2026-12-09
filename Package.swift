// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CorsairWinds",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "CorsairWindsCore", targets: ["CorsairWindsCore"]),
        .library(name: "CorsairWindsMedia", targets: ["CorsairWindsMedia"]),
        .executable(name: "CorsairWinds", targets: ["CorsairWindsApp"])
    ],
    targets: [
        .target(
            name: "CorsairWindsCore",
            path: "Sources/CorsairWindsCore"
        ),
        .target(
            name: "CorsairWindsMedia",
            dependencies: ["CorsairWindsCore"],
            path: "Sources/CorsairWindsMedia",
            resources: [
                .copy("Resources/Art")
            ]
        ),
        .executableTarget(
            name: "CorsairWindsApp",
            dependencies: ["CorsairWindsCore", "CorsairWindsMedia"],
            path: "Sources/CorsairWindsApp"
        ),
        .testTarget(
            name: "CorsairWindsCoreTests",
            dependencies: ["CorsairWindsCore", "CorsairWindsMedia"],
            path: "Tests/CorsairWindsCoreTests"
        )
    ]
)
