import AppKit
import Testing
@testable import ViewmasterApp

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
