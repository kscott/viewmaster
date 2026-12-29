import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
struct PageFinderSpec {

  // MARK: Internal

  @MainActor
  struct WithTheBarClosed {
    @Test
    func `the next match is selected on the page`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      window.finder.close()
      window.finder.step(.next)
      try await window.waitForPage("getSelection().toString().toLowerCase()", toBe: "relay")
    }

    @Test
    func `with no match the bar opens to say so`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("lamp")
      window.finder.close()
      window.finder.step(.next)
      try await window.waitForCount("Not found")
    }
  }

  @MainActor
  struct SharedText {
    @Test
    func `text searched for in another app is there on coming back`() async throws {
      let board = NSPasteboard.withUniqueName()
      defer { board.releaseGlobally() }
      let pasteboard = FindPasteboard(board: board)
      board.clearContents()
      board.setString("from elsewhere", forType: .string)
      NotificationCenter.default.post(name: NSApplication.didBecomeActiveNotification, object: nil)
      try await Wait.until { pasteboard.text == "from elsewhere" }
    }

    @Test
    func `using the selection finds it, and goes on from there`() async throws {
      let window = try await TestWindow(files: note)
      window.finder.open()
      try await window.run("(text => getSelection().setBaseAndExtent(text, 4, text, 9))(document.querySelector('p').firstChild)")
      window.finder.useSelection()
      try await window.waitForCount("2 of 3")
    }

    @Test
    func `with nothing selected, using the selection keeps the search`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      try await window.run("getSelection().removeAllRanges()")
      window.finder.useSelection()
      try await window.run("true")
      #expect(window.finder.text == "relay")
    }
  }

  @MainActor
  struct Searching {
    @Test
    func `a page that loads again is searched again`() async throws {
      let window = try await TestWindow(files: note)
      try await window.find("relay")
      window.finder.step(.next)
      try await window.waitForCount("2 of 3")

      // As WebKit does when the Mac ends an idle page's process: the page really loads again.
      let page = try #require(window.finder.script.page)
      page.navigationDelegate?.webViewWebContentProcessDidTerminate?(page)
      try await window.waitForCount("1 of 3")
    }

    @Test
    func `Return pressed before the answer still goes to the next match`() async throws {
      let window = try await TestWindow(files: note)
      window.finder.open()
      window.finder.didType("relay")
      window.finder.step(.next)
      try await window.waitForCount("2 of 3")
    }

    @Test
    func `a page that can't be searched says so`() async throws {
      let window = try await TestWindow(files: note)
      try await window.run("viewmasterFind.search = () => { throw new Error('broken') }")
      window.finder.open()
      window.finder.didType("relay")
      try await window.waitForCount("Can’t search")
    }

    @Test
    func `Jump to Selection goes back to the current match`() async throws {
      let window = try await TestWindow(files: ["note.md": "relay" + String(repeating: "\n\nMore", count: 300)])
      try await window.find("relay")
      try await window.run("scrollTo(0, 5000)")
      window.finder.jumpToSelection()
      try await window.waitForPage("viewmasterFind.currentOnScreen() !== null", toBe: "true")
    }

    @Test
    func `with nothing found, Jump to Selection goes to what's selected`() async throws {
      let window = try await TestWindow(files: ["note.md": "relay" + String(repeating: "\n\nMore", count: 300)])
      try await window.run("getSelection().selectAllChildren(document.querySelector('p')); scrollTo(0, 5000)")
      window.finder.jumpToSelection()
      try await window.waitForPage("scrollY < 1000", toBe: "true")
    }
  }

  // MARK: Private

  private static let note: KeyValuePairs = ["note.md": "# Relay\n\nThe relay clicks. Replace the relay."]

}
