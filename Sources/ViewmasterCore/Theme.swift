import Foundation

/// A bundled theme: the file names of its stylesheet and code colors, and the colors the app
/// draws around the page.
public struct Theme: Equatable, Sendable {

  /// Marked's GitHub theme with Highlight.js's GitHub colors (Resources/Theme/SOURCES.md).
  public static let github = Theme(
    name: "GitHub",
    stylesheet: "github.css",
    lightSyntax: "syntax-github.css",
    darkSyntax: "syntax-github-dark.css",
    page: ThemeColor(light: RGBColor(hex: 0xFF_FF_FF), dark: RGBColor(hex: 0x25_2A_2A)),
    sidebarTint: 0.5,
    accent: ThemeColor(light: RGBColor(hex: 0xE0_38_3E), dark: RGBColor(hex: 0xFF_52_57)),
  )

  public let name: String
  public let stylesheet: String
  public let lightSyntax: String
  public let darkSyntax: String

  /// The page's background, the same as the stylesheet's: AppKit can't read CSS, so it's given
  /// here too, and `ThemeSpec` checks the two agree.
  public let page: ThemeColor

  /// How strongly the page's color washes over the sidebar's glass, 0 to 1.
  public let sidebarTint: Double

  /// Viewmaster's own accent, for when the system's accent is Multicolor: the system's Red
  /// accent as macOS 27 draws it, measured from `controlAccentColor`. The icon's deep red read as
  /// "sinister" in dark and "very dark blood red" in light (Ken, 2026-12-08).
  public let accent: ThemeColor

}
