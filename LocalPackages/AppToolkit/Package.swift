// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "AppToolkit",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "DesignSystem", targets: ["DesignSystem"]),
        .library(name: "AppNavigation", targets: ["AppNavigation"])
    ],
    dependencies: [],
    targets: [
        .target(name: "DesignSystem"),
        .target(name: "AppNavigation"),
        .testTarget(
            name: "AppNavigationTests",
            dependencies: ["AppNavigation"]
        )
    ]
)
