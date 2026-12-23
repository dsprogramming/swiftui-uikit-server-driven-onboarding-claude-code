// swift-tools-version: 6.0
import PackageDescription

// A tool of its own, so nothing that ships depends on it.
let package = Package(
    name: "DesignKit",
    platforms: [.macOS(.v15)],
    dependencies: [.package(path: "../../LocalPackages/DesignSystem")],
    targets: [
        .executableTarget(name: "DesignKit", dependencies: ["DesignSystem"])
    ]
)
