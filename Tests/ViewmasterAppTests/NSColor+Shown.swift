import AppKit

extension NSColor {
  /// The color as it's drawn in light mode, in numbers: two that look the same are equal, however they were made.
  var shown: [Int]? {
    var parts: [Int]?

    NSAppearance(named: .aqua)?.performAsCurrentDrawingAppearance {
      parts = usingColorSpace(.sRGB).map { color in
        [color.redComponent, color.greenComponent, color.blueComponent].map { Int(($0 * 255).rounded()) }
      }
    }

    return parts
  }
}
