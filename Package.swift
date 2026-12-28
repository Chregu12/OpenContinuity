// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "OpenContinuity",
    platforms: [.macOS(.v13)],
    targets: [.executableTarget(name: "OpenContinuity", path: "Sources")]
)
