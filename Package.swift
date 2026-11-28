// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "KonnektorenDashboard",
    platforms: [.macOS(.v14)],
    products: [.executable(name: "KonnektorenDashboard", targets: ["KonnektorenDashboard"])],
    targets: [
        .target(name: "Catalog", path: "Catalog"),
        .executableTarget(
            name: "KonnektorenDashboard", dependencies: ["Catalog"], path: ".",
            exclude: ["Catalog", "Tests", "Widget", "Scripts", "README.md", "ARCHITECTURE.md", "DESIGN.md", "Navigation.md"],
            sources: ["App", "Dashboard", "Platform"],
            resources: [.process("Resources")]
        ),
        .testTarget(name: "CatalogTests", dependencies: ["Catalog"], path: "Tests")
    ]
)
