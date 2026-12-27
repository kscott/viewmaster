import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
struct ZoomToolbarItemSpec {

  // MARK: Internal

  @MainActor
  struct Clicks {
    @Test
    func `the plus makes the page's text bigger`() async throws {
      let window = try await TestWindow()
      try window.click("Make text bigger")
      try await window.waitForPage(textSize, toBe: "\(TextSize.normal.moved(.bigger).percent)%")
    }

    @Test
    func `the minus makes it smaller`() async throws {
      let window = try await TestWindow()
      try window.click("Make text smaller")
      try await window.waitForPage(textSize, toBe: "\(TextSize.normal.moved(.smaller).percent)%")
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

      let biggest = try #require(window.model.textSize)
      try await window.waitForPage(textSize, toBe: "\(biggest.percent)%")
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

  // MARK: Private

  private static let textSize = "document.documentElement.style.getPropertyValue('--viewmaster-text-size')"

}
