// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ThemeCanvasCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "ThemeCanvasCore", targets: ["ThemeCanvasCore"]),
    ],
    targets: [
        .target(
            name: "ThemeCanvasCore",
            resources: [
                .process("Resources/Backdrops.xcassets"),
                .process("Resources/Stickers.xcassets"),
                .process("Resources/Textures.xcassets"),
                .copy("Resources/ThemePacks"),
            ]
        ),
        .testTarget(name: "ThemeCanvasCoreTests", dependencies: ["ThemeCanvasCore"]),
    ]
)
