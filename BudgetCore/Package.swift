// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BudgetCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "BudgetCore", targets: ["BudgetCore"])
    ],
    targets: [
        .target(name: "BudgetCore"),
        .testTarget(name: "BudgetCoreTests", dependencies: ["BudgetCore"])
    ]
)
