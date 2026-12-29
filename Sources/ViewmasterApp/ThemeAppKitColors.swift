import AppKit
import ViewmasterCore

/// The theme's colors as AppKit draws them: a light and dark pair, and the sidebar's accent
/// (research R6).
extension NSColor {

  // MARK: Lifecycle

  /// Spelled out: AppKit still carries QuickDraw's own `RGBColor`.
  convenience init(_ color: ViewmasterCore.RGBColor) {
    self.init(srgbRed: color.red, green: color.green, blue: color.blue, alpha: 1)
  }

  /// A theme color that follows light and dark.
  convenience init(_ color: ThemeColor) {
    self.init(name: nil) { appearance in
      let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
      return NSColor(isDark ? color.dark : color.light)
    }
  }

  // MARK: Internal

  /// The system's accent, or Viewmaster's own under Multicolor, where an app shows its own
  /// (FR-017). Multicolor is the one choice that leaves the global `AppleAccentColor` unset.
  static func sidebarAccent(
    _ theme: Theme,
    isMulticolor: Bool = UserDefaults.standard.object(forKey: "AppleAccentColor") == nil,
  ) -> NSColor {
    isMulticolor ? NSColor(theme.accent) : .controlAccentColor
  }

}
