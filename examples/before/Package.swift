// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Plantly",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "Plantly", path: "Sources")
    ]
)
