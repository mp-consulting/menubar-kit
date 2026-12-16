// swift-tools-version:6.1

import PackageDescription

let package = Package(
    name: "menubar-kit",
    platforms: [.macOS(.v14)],
    products: [
        // The group and the SwiftUI panel (`MenuBarPanel`); re-exports MPMenuBarCore.
        .library(name: "MPMenuBarKit", targets: ["MPMenuBarKit"]),
        // The group, its messages and the shared icon, with AppKit only: for apps that must not load SwiftUI.
        .library(name: "MPMenuBarCore", targets: ["MPMenuBarCore"]),
    ],
    targets: [
        .target(name: "MPMenuBarCore"),
        .target(name: "MPMenuBarKit", dependencies: ["MPMenuBarCore"]),
        .testTarget(name: "MPMenuBarCoreTests", dependencies: ["MPMenuBarCore"]),
    ]
)
