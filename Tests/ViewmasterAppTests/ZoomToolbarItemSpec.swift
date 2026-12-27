import Testing
import ViewmasterCore
@testable import ViewmasterApp

enum ZoomToolbarItemSpec {
  @MainActor
  struct Clicks {
    @Test
    func `the plus makes a note's text bigger`() async throws {
      let window = try await TestWindow()
      try window.click("Make text bigger")
      #expect(window.model.textSize == TextSize(percent: 115))
    }

    @Test
    func `the minus makes it smaller`() async throws {
      let window = try await TestWindow()
      try window.click("Make text smaller")
      #expect(window.model.textSize == TextSize.normal.moved(.smaller))
    }
  }

  @MainActor
  struct Dimming {
    @Test
    func `text at its biggest dims the plus`() async throws {
      let window = try await TestWindow()

      while window.model.canResize(.step(.bigger)) {
        window.model.resize(.step(.bigger))
      }

      try await window.wait { (try? window.isEnabled("Make text bigger")) == false }
      #expect(try window.isEnabled("Make text smaller"))
    }
  }

  @MainActor
  struct WhileFinding {
    @Test
    func `the buttons stay where they are`() async throws {
      let window = try await TestWindow()
      let places = window.toolbarPlaces
      window.finder.open()
      try await window.wait { window.searchField != nil }
      #expect(window.toolbarPlaces == places)
    }
  }
}
