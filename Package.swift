// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StateIdentityLab",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "StateModel", targets: ["StateModel"]),
        .library(name: "StateLabUI", targets: ["StateLabUI"])
    ],
    targets: [
        .target(name: "StateModel"),
        .target(name: "StateLabUI", dependencies: ["StateModel"]),
        .testTarget(name: "StateModelTests", dependencies: ["StateModel"])
    ]
)
