// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "ConfirmationKit",
    platforms: [
        .iOS(.v18),
        .macOS(.v15), // Lets the unit tests run on a Mac, without an iPhone.
    ],
    products: [
        .library(name: "ConfirmationKit", targets: ["ConfirmationKit"]),
    ],
    targets: [
        .target(name: "ConfirmationKit"),
        .testTarget(name: "ConfirmationKitTests", dependencies: ["ConfirmationKit"]),
    ]
)
