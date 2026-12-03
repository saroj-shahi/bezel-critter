// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "BezelCritter",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "BezelCritter", targets: ["BezelCritter"])
    ],
    targets: [
        .executableTarget(
            name: "BezelCritter",
            path: "Sources/BezelCritter"
        ),
        .testTarget(
            name: "BezelCritterTests",
            dependencies: ["BezelCritter"],
            path: "Tests/BezelCritterTests"
        )
    ]
)
