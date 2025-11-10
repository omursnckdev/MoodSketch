// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MoodSketch",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "MoodSketch",
            targets: ["MoodSketch"])
    ],
    dependencies: [
        .package(url: "https://github.com/google/generative-ai-swift.git", from: "0.5.0")
    ],
    targets: [
        .target(
            name: "MoodSketch",
            dependencies: [
                .product(name: "GoogleGenerativeAI", package: "generative-ai-swift")
            ]
        )
    ]
)
