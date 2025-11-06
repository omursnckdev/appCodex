// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PregnancyTracker",
    platforms: [
        .iOS(.v17)
    ],
    products: [
        .library(
            name: "PregnancyTracker",
            targets: ["PregnancyTracker"])
    ],
    dependencies: [
        .package(url: "https://github.com/firebase/firebase-ios-sdk.git", from: "10.20.0"),
        .package(url: "https://github.com/google/generative-ai-swift.git", from: "0.4.0")
    ],
    targets: [
        .target(
            name: "PregnancyTracker",
            dependencies: [
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseStorage", package: "firebase-ios-sdk"),
                .product(name: "GoogleGenerativeAI", package: "generative-ai-swift")
            ],
            path: "PregnancyTracker"
        )
    ]
)
