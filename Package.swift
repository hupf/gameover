// swift-tools-version:5.10
import PackageDescription

let package = Package(
    name: "GameOver",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(name: "GameOver", path: "Sources/GameOver"),
    ]
)
