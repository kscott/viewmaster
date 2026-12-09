import Foundation

/// A bundled theme: the file names of its stylesheet and code colors, and the accent the app
/// draws in the sidebar.
public struct Theme: Equatable, Sendable {

  /// Marked's GitHub theme with Highlight.js's GitHub colors (Resources/Theme/SOURCES.md).
  public static let github = Theme(
    name: "GitHub",
    stylesheet: "github.css",
    lightSyntax: "syntax-github.css",
    darkSyntax: "syntax-github-dark.css",
    accent: ThemeColor(light: RGBColor(hex: 0xE0_38_3E), dark: RGBColor(hex: 0xFF_52_57)),
  )

  public let name: String
  public let stylesheet: String
  public let lightSyntax: String
  public let darkSyntax: String

  /// Viewmaster's own accent, for when the system's accent is Multicolor: the system's Red
  /// accent as macOS 27 draws it, measured from `controlAccentColor`. The icon's deep red read as
  /// "sinister" in dark and "very dark blood red" in light (Ken, 2026-12-08).
  public let accent: ThemeColor

}
