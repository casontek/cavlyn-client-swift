// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Cavlyn",
    platforms: [
        .iOS(.v13),
        .macOS(.v11)
    ],
    products: [
        .library(
            name: "Cavlyn",
            targets: ["Cavlyn"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "Cavlyn",
            dependencies: [],
            path: "Sources/Cavlyn"
        ),
        .testTarget(
            name: "CavlynTests",
            dependencies: ["Cavlyn"],
            path: "Tests/CavlynTests"
        ),
    ]
)
