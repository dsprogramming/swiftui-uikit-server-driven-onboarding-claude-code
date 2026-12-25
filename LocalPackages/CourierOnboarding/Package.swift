// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CourierOnboarding",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "CourierDomain", targets: ["CourierDomain"]),
        .library(name: "CourierData", targets: ["CourierData"]),
        .library(name: "CourierUI", targets: ["CourierUI"])
    ],
    dependencies: [
        .package(path: "../AppToolkit"),
        .package(path: "../DesignSystem")
    ],
    targets: [
        .target(name: "CourierDomain"),
        .target(
            name: "CourierData",
            dependencies: ["CourierDomain"],
            resources: [.process("Resources")]
        ),
        .target(
            name: "CourierUI",
            dependencies: [
                "CourierDomain",
                .product(name: "AppNavigation", package: "AppToolkit"),
                .product(name: "DesignSystem", package: "DesignSystem")
            ]
        ),
        .testTarget(
            name: "CourierOnboardingTests",
            dependencies: ["CourierDomain", "CourierData", "CourierUI"],
            resources: [.copy("Specification")]
        )
    ]
)
