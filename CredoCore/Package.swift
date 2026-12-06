// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "CredoCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "CredoCore", targets: ["CredoCore"])
    ],
    targets: [
        .target(name: "CredoCore", resources: [.process("Resources")]),
        .testTarget(name: "CredoCoreTests", dependencies: ["CredoCore"], resources: [.copy("Fixtures")])
    ]
)
