// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "XiYuFanYi",
    defaultLocalization: "zh-Hans",
    platforms: [
        .macOS("26.0")
    ],
    products: [
        .executable(name: "XiYuFanYi", targets: ["XiYuFanYi"])
    ],
    targets: [
        .target(
            name: "TranslationCore",
            path: "Sources/TranslationCore"
        ),
        .executableTarget(
            name: "XiYuFanYi",
            dependencies: ["TranslationCore"],
            path: "Sources/XiYuFanYi"
        ),
        .testTarget(
            name: "TranslationCoreTests",
            dependencies: ["TranslationCore"],
            path: "Tests/TranslationCoreTests"
        )
    ],
    swiftLanguageModes: [.v5]
)
