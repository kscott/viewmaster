import AppKit
import ViewmasterCore

/// The theme's colors as AppKit draws them: the page color, light or dark, and the sidebar's
/// accent (research R5, R6).
extension NSColor {

  // MARK: Lifecycle

  /// Spelled out: AppKit still carries QuickDraw's own `RGBColor`.
  convenience init(_ color: ViewmasterCore.RGBColor, alpha: Double = 1) {
    self.init(srgbRed: color.red, green: color.green, blue: color.blue, alpha: alpha)
  }

  /// A theme color that follows light and dark.
  convenience init(_ color: ThemeColor, alpha: Double = 1) {
    self.init(name: nil) { appearance in
      let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
      return NSColor(isDark ? color.dark : color.light, alpha: alpha)
    }
  }

  // MARK: Internal

  /// The page's color at the theme's sidebar strength.
  static func sidebarWash(_ theme: Theme) -> NSColor {
    NSColor(theme.page, alpha: theme.sidebarTint)
  }

  /// The system's accent, or Viewmaster's own under Multicolor, where an app shows its own
  /// (FR-017). Multicolor is the one choice that leaves the global `AppleAccentColor` unset.
  static func sidebarAccent(_ theme: Theme) -> NSColor {
    UserDefaults.standard.object(forKey: "AppleAccentColor") == nil ? NSColor(theme.accent) : .controlAccentColor
  }

}
