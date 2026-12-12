// swift-tools-version:6.0
import PackageDescription

let package = Package(
    name: "TicUsage",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "TicUsage",
            path: "Sources/TicUsage",
            swiftSettings: [.swiftLanguageMode(.v5)]
        )
    ]
)
