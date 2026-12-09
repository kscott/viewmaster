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
}
