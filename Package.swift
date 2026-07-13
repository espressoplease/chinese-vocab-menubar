// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "ChineseVocab",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "ChineseVocab",
            resources: [.process("Resources")]
        )
    ]
)
