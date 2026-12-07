// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LocalWebcam",
    platforms: [.macOS(.v14)],
    products: [
        .executable(name: "LocalWebcam", targets: ["LocalWebcam"])
    ],
    targets: [
        .executableTarget(
            name: "LocalWebcam",
            path: "Sources/LocalWebcam"
        )
    ]
)
