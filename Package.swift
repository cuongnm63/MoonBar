// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MoonBar",
    platforms: [.macOS(.v26)],
    targets: [
        .executableTarget(name: "MoonBar"),
        .testTarget(name: "MoonBarTests", dependencies: ["MoonBar"]),
    ]
)
