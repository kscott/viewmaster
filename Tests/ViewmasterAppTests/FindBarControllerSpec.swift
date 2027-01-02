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
      try await window.waitForCount("1 of 3")
    }

    @Test
    func `text that isn't there says so`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("lamp")
      try await window.waitForCount("Not found")
    }

    @Test
    func `Return goes to the next match`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try window.press(#selector(NSResponder.insertNewline(_:)))
      try await window.waitForCount("2 of 3")
    }

    @Test
    func `Shift-Return goes to the match before`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try window.press(#selector(NSResponder.insertNewline(_:)), holding: .shift)
      try await window.waitForCount("3 of 3")
    }

    @Test
    func `another key's command is left to the field`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try window.press(#selector(NSResponder.deleteBackward(_:)))
      try await window.wait { window.finder.text == "rela" }
    }

    /// A search field sends what was typed a moment later too, which brought the old search back (#142).
    @Test
    func `a search changed before the field sends the old one stays changed`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      let field = try #require(window.searchField)
      window.finder.didType("clicks")
      field.sendAction(field.action, to: field.target)
      #expect(window.finder.text == "clicks")
    }

    @Test
    func `Escape closes the bar`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try window.press(#selector(NSResponder.cancelOperation(_:)))
      try await window.wait { window.searchField == nil }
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
      try await window.waitForCount("2 of 3")
    }

    @Test
    func `the left arrow wraps around to the last match`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try await window.wait { (try? window.isEnabled("Find previous")) == true }
      try window.click("Find previous")
      try await window.waitForCount("3 of 3")
    }

    @Test
    func `the arrows are dimmed with nothing found`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("lamp")
      #expect(try !window.isEnabled("Find next"))
    }

    @Test
    func `the field's clear button clears the search`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      let field = try #require(window.searchField)
      let button = field.cancelButtonBounds
      let place = field.convert(NSPoint(x: button.midX, y: button.midY), to: nil)

      // The text being typed covers the button's place until the field has made room for it (#159).
      try await window.wait { !(window.window.contentView?.superview?.hitTest(place) is NSTextView) }
      try window.click(at: place)
      try await window.wait { window.finder.text.isEmpty }
    }
  }

  @MainActor
  struct Keyboard {
    @Test
    func `Done gives the keyboard to the page`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try window.click("Done")
      #expect(window.window.firstResponder === window.finder.webView)
    }

    @Test
    func `opening it again brings the keyboard back to the field`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      window.window.makeFirstResponder(window.finder.webView)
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
      try await window.waitForCount("1 of 2")
    }

    @Test
    func `a recent search is looked for again`() async throws {
      let window = try await TestWindow(files: note)
      try await window.searchTwice()
      try choose("relay", in: window)
      try await window.waitForCount("1 of 3")
    }

    @Test
    func `recent searches can be cleared`() async throws {
      let window = try await TestWindow(files: note)
      try await window.searchTwice()
      try choose("Clear Recent Searches", in: window)
      try await window.wait { window.searchField?.searchMenuTemplate?.item(withTitle: "relay") == nil }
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
