// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "OrpheusKit",
    platforms: [.macOS(.v15), .iOS(.v18)],
    products: [
        .library(name: "OrpheusCore", targets: ["OrpheusCore"]),
        .library(name: "OrpheusStorage", targets: ["OrpheusStorage"]),
    ],
    targets: [
        .target(name: "OrpheusCore"),
        .target(name: "OrpheusStorage", dependencies: ["OrpheusCore"]),
        .testTarget(name: "OrpheusCoreTests", dependencies: ["OrpheusCore"]),
        .testTarget(name: "OrpheusStorageTests", dependencies: ["OrpheusStorage"]),
    ]
)
