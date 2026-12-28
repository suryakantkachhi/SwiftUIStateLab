// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "StateIdentityLab",
    products: [.library(name: "StateModel", targets: ["StateModel"])],
    targets: [
        .target(name: "StateModel"),
        .testTarget(name: "StateModelTests", dependencies: ["StateModel"])
    ]
)
