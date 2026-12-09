import Foundation
import Testing
@testable import ViewmasterCore

enum ThemeSpec {

  // MARK: Internal

  struct GitHub {
    @Test
    func `the GitHub theme uses Marked's GitHub stylesheet`() {
      #expect(Theme.github.stylesheet == "github.css")
    }
  }

  /// The page colors are in the stylesheet and in `Theme`, because AppKit can't read CSS; these
  /// keep the two the same.
  struct PageColors {
    @Test
    func `the light page color is the stylesheet's page background`() throws {
      #expect(try background(of: "#wrapper body") == Theme.github.page.light)
    }

    @Test
    func `the dark page color is the stylesheet's dark page background`() throws {
      #expect(try background(of: ".inverted #wrapper") == Theme.github.page.dark)
    }
  }

  struct Sidebar {
    @Test
    func `the sidebar's wash starts at half strength`() {
      #expect(Theme.github.sidebarTint == 0.5)
    }

    /// Ken, 2026-12-08: the icon's deep red was "very dark blood red in light mode".
    @Test
    func `Viewmaster's light accent is the system's Red accent in light`() {
      #expect(Theme.github.accent.light == RGBColor(hex: 0xE0_38_3E))
    }

    /// Ken, 2026-12-08: the deep red "is pretty sinister in dark mode"; the system's Red accent
    /// looked better than a red picked by hand.
    @Test
    func `Viewmaster's dark accent is the system's Red accent in dark`() {
      #expect(Theme.github.accent.dark == RGBColor(hex: 0xFF_52_57))
    }
  }

  // MARK: Private

  /// The background color in the bundled stylesheet's last rule for `selector`.
  private static func background(of selector: String) throws -> RGBColor {
    let files = try ThemeFiles(theme: .github, resources: Bundle.module.bundleURL.deletingLastPathComponent())
    let css = try String(contentsOf: files.stylesheet, encoding: .utf8)
    let rule = try #require(css.ranges(of: "\(selector) {").last)
    let body = try #require(css[rule.upperBound...].split(separator: "}").first)
    let declaration = try #require(body.split(separator: ";").last { $0.contains("background") })
    let value = try #require(declaration.split(separator: ":").last).trimmingCharacters(in: .whitespacesAndNewlines)
    return try #require(color(value))
  }

  /// A CSS color written `#rgb`, `#rrggbb` or `rgb(r, g, b)`.
  private static func color(_ value: String) -> RGBColor? {
    if value.hasPrefix("rgb(") {
      let parts = value.dropFirst(4).dropLast().split(separator: ",")
        .compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }

      return parts.count == 3 ? RGBColor(red: parts[0] / 255, green: parts[1] / 255, blue: parts[2] / 255) : nil
    }

    let digits = String(value.dropFirst())
    let full = digits.count == 3 ? digits.map { "\($0)\($0)" }.joined() : digits
    return UInt32(full, radix: 16).map(RGBColor.init(hex:))
  }

}
