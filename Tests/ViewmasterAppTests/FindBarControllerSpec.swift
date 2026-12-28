import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

// MARK: - FindBarControllerSpec

@Suite(.oneAtATime)
struct FindBarControllerSpec {

  // MARK: Internal

  @MainActor
  struct Typing {
    @Test
    func `typing finds the first match`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      #expect(window.finder.label == "1 of 3")
    }

    @Test
    func `text that isn't there says so`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("lamp")
      #expect(window.finder.label == "Not found")
    }

    @Test
    func `Return goes to the next match`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try window.press(#selector(NSResponder.insertNewline(_:)))
      #expect(window.finder.label == "2 of 3")
    }

    @Test
    func `Shift-Return goes to the match before`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try window.press(#selector(NSResponder.insertNewline(_:)), holding: .shift)
      #expect(window.finder.label == "3 of 3")
    }

    @Test
    func `another key's command is left to the field`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try window.press(#selector(NSResponder.deleteBackward(_:)))
      try await window.wait { window.finder.text == "rela" }
    }

    @Test
    func `Escape closes the bar`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try window.press(#selector(NSResponder.cancelOperation(_:)))
      #expect(!window.finder.isOpen)
    }
  }

  @MainActor
  struct Clicks {
    @Test
    func `the right arrow goes to the next match`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try await window.wait { (try? window.isEnabled("Find next")) == true }
      try window.click("Find next")
      #expect(window.finder.label == "2 of 3")
    }

    @Test
    func `the left arrow wraps around to the last match`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try await window.wait { (try? window.isEnabled("Find previous")) == true }
      try window.click("Find previous")
      #expect(window.finder.label == "3 of 3")
    }

    @Test
    func `the arrows are dimmed with nothing found`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("lamp")
      #expect(try !window.isEnabled("Find next"))
    }
  }

  @MainActor
  struct Keyboard {
    @Test
    func `Done gives the keyboard to the page`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try window.click("Done")
      #expect(window.window.firstResponder === window.finder.script.page)
    }

    @Test
    func `opening it again brings the keyboard back to the field`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      window.window.makeFirstResponder(window.finder.script.page)
      window.finder.open()
      #expect(window.isTypingInField)
    }
  }

  @MainActor
  struct Menu {

    // MARK: Internal

    @Test
    func `an option changes what's found`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try choose("Ignore Case", in: window)
      try await window.wait { window.finder.label == "1 of 2" }
    }

    @Test
    func `a recent search is looked for again`() async throws {
      let window = try await TestWindow(files: note)
      try await window.searchTwice()
      try choose("relay", in: window)
      try await window.wait { window.finder.label == "1 of 3" }
    }

    @Test
    func `recent searches can be cleared`() async throws {
      let window = try await TestWindow(files: note)
      try await window.searchTwice()
      try choose("Clear Recent Searches", in: window)
      #expect(window.finder.recentSearches == RecentSearches())
    }

    // MARK: Private

    private func choose(_ title: String, in window: TestWindow) throws {
      let menu = try #require(window.searchField?.searchMenuTemplate)
      let index = menu.indexOfItem(withTitle: title)
      try #require(index >= 0, "There's no “\(title)”.")
      menu.performActionForItem(at: index)
    }

  }

  @MainActor
  struct AnotherFile {
    @Test
    func `showing another file closes the bar`() async throws {
      let window = try await TestWindow(files: ["note.md": "relay", "other.md": "# Other"])
      try await window.find("relay")
      try await window.select("other.md")
      try await window.wait { window.searchField == nil }
      #expect(!window.finder.isOpen)
    }
  }

  // MARK: Private

  private static let note: KeyValuePairs = ["note.md": "# Relay\n\nThe relay clicks. Replace the relay."]

}

extension TestWindow {
  /// Looks for “relay”, which makes it a recent search, and then for something else.
  fileprivate func searchTwice() async throws {
    try await find("relay")
    finder.step(.next)
    finder.didType("clicks")
    try await wait { finder.label == "1 of 1" && searchField?.searchMenuTemplate?.item(withTitle: "relay") != nil }
  }
}
