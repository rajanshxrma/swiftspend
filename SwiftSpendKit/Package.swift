// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "SwiftSpendKit",
    platforms: [.macOS(.v13), .iOS(.v16)],
    products: [
        .library(name: "SwiftSpendKit", targets: ["SwiftSpendKit"])
    ],
    targets: [
        .target(name: "SwiftSpendKit"),
        .testTarget(name: "SwiftSpendKitTests", dependencies: ["SwiftSpendKit"]),
    ]
)
