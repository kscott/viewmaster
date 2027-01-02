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
    page: ThemeColor(light: RGBColor(hex: 0xFF_FF_FF), dark: RGBColor(hex: 0x25_2A_2A)),
    darkPaper: RGBColor(hex: 0xE6_E5_E3),
    match: RGBColor(hex: 0xFF_E5_8A),
    currentMatch: RGBColor(hex: 0xFF_9F_0A),
  )

  public let name: String
  public let stylesheet: String
  public let lightSyntax: String
  public let darkSyntax: String

  /// Viewmaster's own accent, for when the system's accent is Multicolor: the system's Red
  /// accent as macOS 27 draws it, measured from `controlAccentColor`. The icon's deep red read as
  /// "sinister" in dark and "very dark blood red" in light (Ken, 2026-12-08).
  public let accent: ThemeColor

  /// The page's background, as the stylesheet has it.
  public let page: ThemeColor

  /// What a PDF's white paper is in dark mode: the pale tint behind pictures and HTML pages, as the stylesheets
  /// have it (spec 012, FR-004).
  public let darkPaper: RGBColor

  /// What Find marks a match and the current match with in a PDF, as `find.css` does on a page.
  public let match: RGBColor
  public let currentMatch: RGBColor

  /// Laid thinly over the path bar and status bar, it brings them to the toolbar's tone, which is a
  /// little lighter than the page. Measured on macOS 27 (Ken, 2026-12-25: "I want top and bottom bars
  /// in vw to be consistent with each other").
  public var bottomBars: ThemeColor {
    ThemeColor(light: page.light.lightened(by: 0.1), dark: page.dark.lightened(by: 0.1))
  }

}
