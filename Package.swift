// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "XcodeCleaner",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "XcodeCleaner",
            path: "Sources/XcodeCleaner",
            resources: [
                .copy("Resources")
            ]
        )
    ]
)
