import Foundation
import Testing
@testable import ViewmasterCore

enum ThemeSpec {
  struct GitHub {
    @Test
    func `the GitHub theme uses Marked's GitHub stylesheet`() {
      #expect(Theme.github.stylesheet == "github.css")
    }
  }

  struct Accent {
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

  struct Page {

    // MARK: Internal

    @Test
    func `the light page color is the stylesheet's`() throws {
      try #require(Theme.github.page.light == RGBColor(hex: 0xFF_FF_FF))
      #expect(try stylesheet().contains("#wrapper {\n  background-color: #fff;"))
    }

    @Test
    func `the dark page color is the stylesheet's`() throws {
      try #require(Theme.github.page.dark == RGBColor(red: 37 / 255, green: 42 / 255, blue: 42 / 255))
      #expect(try stylesheet().contains(".inverted #wrapper {\n    background: rgb(37, 42, 42);"))
    }

    // MARK: Private

    private func stylesheet() throws -> String {
      let resources = Bundle.module.bundleURL.deletingLastPathComponent()
      let theme = try ThemeFiles(theme: .github, resources: resources)
      return try String(contentsOf: theme.stylesheet, encoding: .utf8)
    }

  }

  struct BottomBars {
    @Test
    func `the bottom bars are lighter than a dark page`() {
      #expect(Theme.github.bottomBars.dark.green > Theme.github.page.dark.green)
    }

    @Test
    func `the bottom bars are as white as a white page`() {
      #expect(Theme.github.bottomBars.light == Theme.github.page.light)
    }
  }
}
