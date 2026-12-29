import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@MainActor
struct ThemeAppKitColorsSpec {
  @Test
  func `under Multicolor the sidebar has Viewmaster's own accent`() {
    #expect(NSColor.sidebarAccent(.github, isMulticolor: true).shown == [0xE0, 0x38, 0x3E])
  }

  @Test
  func `under a color he chose the sidebar has that one`() {
    #expect(NSColor.sidebarAccent(.github, isMulticolor: false) == .controlAccentColor)
  }
}
