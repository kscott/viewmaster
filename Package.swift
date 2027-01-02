// swift-tools-version: 6.2

import PackageDescription

let package = Package(
  name: "Viewmaster",
  platforms: [.macOS("27.0")],
  products: [
    .executable(name: "viewmaster-app", targets: ["ViewmasterApp"]),
    .executable(name: "viewmaster-release", targets: ["ViewmasterRelease"]),
  ],
  dependencies: [
    .package(url: "https://github.com/ApexMarkdown/apex.git", from: "1.1.65"),
    // Airbnb Swift Style Guide: `swift package format` plugin with pinned SwiftFormat and SwiftLint.
    // Pinned to a master commit: the last tag (1.2.0, Dec 2025) predates its Swift 6.4 config.
    .package(url: "https://github.com/airbnb/swift", revision: "b70e94302e6d92b7ea57ef5aa3d97bc719a64fad"),
    // In-app updates (spec 002). Exact: scripts/release depends on its sign_update's output.
    .package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.11.2"),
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
      dependencies: ["ViewmasterCore", .product(name: "Sparkle", package: "Sparkle")],
      // Bundle files build-app places; AppIcon.svg is the source scripts/make-icon renders.
      exclude: ["Info.plist", "AppIcon.svg", "AppIcon.icns"],
      // build-app puts Sparkle.framework in Contents/Frameworks; SwiftPM links it but never
      // bundles it, and its own rpath only reaches the build folder.
      linkerSettings: [.unsafeFlags(["-Xlinker", "-rpath", "-Xlinker", "@executable_path/../Frameworks"])],
    ),
    // scripts/release's way into Core's release decisions: reads arguments, prints Core's answers.
    .executableTarget(
      name: "ViewmasterRelease",
      dependencies: ["ViewmasterCore"],
    ),
    .testTarget(
      name: "ViewmasterCoreTests",
      dependencies: ["ViewmasterCore"],
    ),
    // Uses the app's own windows, on the screen.
    .testTarget(
      name: "ViewmasterAppTests",
      dependencies: ["ViewmasterApp", .product(name: "Sparkle", package: "Sparkle")],
    ),
    .testTarget(
      name: "ViewmasterReleaseTests",
      dependencies: ["ViewmasterRelease"],
    ),
  ],
)
