// swift-tools-version:5.3
import PackageDescription

let package = Package(
    name: "infusion_ffi",
    platforms: [
        .macOS(.v10_14)
    ],
    products: [
        .library(
            name: "infusion_ffi",
            targets: ["InfusionFFI"]
        ),
    ],
    dependencies: [],
    targets: [
        .binaryTarget(
            name: "InfusionFFI",
            path: "../ios/InfusionFFI.xcframework"
        )
    ]
)
