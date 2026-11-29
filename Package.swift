// swift-tools-version: 6.0

import PackageDescription

let package = Package(
    name: "Viewmaster",
    platforms: [.macOS("26.0")],
    products: [
        .executable(name: "viewmaster-app", targets: ["ViewmasterApp"]),
    ],
    dependencies: [
        .package(url: "https://github.com/ApexMarkdown/apex.git", from: "1.1.56"),
    ],
    targets: [
        // All decisions: file classification, rendering, checkbox toggling. No AppKit or SwiftUI.
        .target(
            name: "ViewmasterCore",
            dependencies: [.product(name: "Apex", package: "apex")]
        ),
        // SwiftUI and AppKit only. Builds views from Core's answers; makes no decisions of its own.
        .executableTarget(
            name: "ViewmasterApp",
            dependencies: ["ViewmasterCore"],
            exclude: ["Info.plist"]
        ),
        .testTarget(
            name: "ViewmasterCoreTests",
            dependencies: ["ViewmasterCore"]
        ),
    ]
)
