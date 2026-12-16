// swift-tools-version:6.1

import PackageDescription

let package = Package(
    name: "menubar-kit",
    platforms: [.macOS(.v14)],
    products: [
        .library(name: "MPMenuBarKit", targets: ["MPMenuBarKit"]),
    ],
    targets: [
        .target(name: "MPMenuBarKit"),
        .testTarget(name: "MPMenuBarKitTests", dependencies: ["MPMenuBarKit"]),
    ]
)
