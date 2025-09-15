// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

// swift-tools-version: 6.1
import PackageDescription

let package = Package(
    name: "SPML",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "SPML", targets: ["SPML"])
    ],
    targets: [
        .target(
            name: "SPML",
//            swiftSettings: [
//                .unsafeFlags(["-Ounchecked"], .when(configuration: .release)),
//            ]
        ),
        // Optional tests:
        // .testTarget(name: "SPMLTests", dependencies: ["SPML"])
    ]
)
 
