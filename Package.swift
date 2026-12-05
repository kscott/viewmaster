// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "Viewmaster",
  platforms: [.macOS("26.0")],
  products: [
    .executable(name: "viewmaster-app", targets: ["ViewmasterApp"])
  ],
  dependencies: [
    .package(url: "https://github.com/ApexMarkdown/apex.git", from: "1.1.56"),
    // Airbnb Swift Style Guide: `swift package format` plugin with pinned SwiftFormat and SwiftLint.
    // Pinned to a master commit: the last tag (1.2.0, Dec 2025) predates its Swift 6.4 config.
    .package(url: "https://github.com/airbnb/swift", revision: "b70e94302e6d92b7ea57ef5aa3d97bc719a64fad"),
  ],
  targets: [
    // All decisions: file classification, rendering, checkbox toggling. No AppKit or SwiftUI.
    .target(
      name: "ViewmasterCore",
      dependencies: [.product(name: "Apex", package: "apex")],
      // The bundled theme: CSS and highlight.js copied from Marked (Resources/Theme/SOURCES.md).
      resources: [.copy("Resources/Theme")],
    ),
    // SwiftUI and AppKit only. Builds views from Core's answers; makes no decisions of its own.
    .executableTarget(
      name: "ViewmasterApp",
      dependencies: ["ViewmasterCore"],
      // Bundle files build-app places; AppIcon.svg is the source scripts/make-icon renders.
      exclude: ["Info.plist", "AppIcon.svg", "AppIcon.icns"],
    ),
    .testTarget(
      name: "ViewmasterCoreTests",
      dependencies: ["ViewmasterCore"],
    ),
  ],
)
