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
        .package(url: "https://github.com/google/generative-ai-swift.git", from: "0.5.0"),
        .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "10.20.0"),
        .package(url: "https://github.com/RevenueCat/purchases-ios.git", from: "4.37.0")
    ],
    targets: [
        .target(
            name: "MoodSketch",
            dependencies: [
                .product(name: "GoogleGenerativeAI", package: "generative-ai-swift"),
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseStorage", package: "firebase-ios-sdk"),
                .product(name: "RevenueCat", package: "purchases-ios")
            ]
        )
    ]
)
