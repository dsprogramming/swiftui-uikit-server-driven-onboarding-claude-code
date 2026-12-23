// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AppComposition",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "AppComposition", targets: ["AppComposition"])
    ],
    dependencies: [
        .package(path: "../CourierOnboarding"),
        .package(path: "../AppToolkit"),
        .package(path: "../DesignSystem")
    ],
    targets: [
        .target(
            name: "AppComposition",
            dependencies: [
                .product(name: "CourierDomain", package: "CourierOnboarding"),
                .product(name: "CourierData", package: "CourierOnboarding"),
                .product(name: "CourierUI", package: "CourierOnboarding"),
                .product(name: "AppNavigation", package: "AppToolkit"),
                .product(name: "DesignSystem", package: "DesignSystem")
            ]
        ),
        .testTarget(
            name: "AppCompositionTests",
            dependencies: [
                "AppComposition",
                .product(name: "CourierData", package: "CourierOnboarding"),
                .product(name: "CourierDomain", package: "CourierOnboarding"),
                .product(name: "CourierUI", package: "CourierOnboarding"),
                .product(name: "AppNavigation", package: "AppToolkit")
            ]
        )
    ]
)
