import Foundation

// MARK: - RGBColor

/// A color as plain components, 0 to 1, for the app to turn into a system color.
public struct RGBColor: Equatable, Sendable {

  // MARK: Lifecycle

  public init(red: Double, green: Double, blue: Double) {
    self.red = red
    self.green = green
    self.blue = blue
  }

  /// A color written as `0xRRGGBB`, as in CSS.
  public init(hex: UInt32) {
    self.init(
      red: Double((hex >> 16) & 0xFF) / 255,
      green: Double((hex >> 8) & 0xFF) / 255,
      blue: Double(hex & 0xFF) / 255,
    )
  }

  // MARK: Public

  public let red: Double
  public let green: Double
  public let blue: Double

  // MARK: Internal

  /// The color with some white mixed in: 0 leaves it as it is, 1 is white.
  func lightened(by white: Double) -> RGBColor {
    RGBColor(
      red: red + (1 - red) * white,
      green: green + (1 - green) * white,
      blue: blue + (1 - blue) * white,
    )
  }

}

// MARK: - ThemeColor

/// A color the theme gives in light and dark.
public struct ThemeColor: Equatable, Sendable {
  public let light: RGBColor
  public let dark: RGBColor
}
