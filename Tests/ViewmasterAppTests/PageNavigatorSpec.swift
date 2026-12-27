import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

@Suite(.oneAtATime)
struct PageNavigatorSpec {

  // MARK: Internal

  @MainActor
  struct Links {
    @Test
    func `a link to another note shows it`() async throws {
      let window = try await TestWindow(files: ["note.md": "[Other](other.md)", "other.md": "# Other"])
      try await window.clickLink("Other")
      try await window.waitForPage("document.querySelector('h1')?.textContent", toBe: "Other")
    }

    @Test
    func `a link to a heading scrolls to it`() async throws {
      let window = try await TestWindow(files: ["note.md": "[Down](#far-down)\n\n\(longText)\n\n# Far Down\n\n\(longText)"])
      try await window.clickLink("Down")
      try await window.waitForPage("window.scrollY > 0 && \(isOnScreen("h1"))", toBe: "true")
    }

    @Test
    func `a link to nothing says so in the status bar`() async throws {
      let window = try await TestWindow(files: ["note.md": "[Gone](gone.md)"])
      try await window.clickLink("Gone")
      try await window.wait { window.model.navigator.statusLine?.text == "Can’t find “gone.md”" }
    }

    @Test
    func `a web link goes to its own app`() async throws {
      let window = try await TestWindow(files: ["note.md": "[Web](https://example.com/page)"])
      var opened: URL?
      window.model.navigator.otherApps.open = { opened = $0
        return true
      }

      try await window.clickLink("Web")
      try await window.wait { opened == URL(string: "https://example.com/page") }
    }

    @Test
    func `a link no app opens says so`() async throws {
      let window = try await TestWindow(files: ["note.md": "[Odd](odd-scheme:thing)"])
      window.model.navigator.otherApps.open = { _ in false }
      try await window.clickLink("Odd")
      try await window.wait { window.model.navigator.statusLine?.text == "No app opens “odd-scheme:thing”" }
    }

    @Test
    func `a link to something that would run shows it in Finder`() async throws {
      let window = try await TestWindow(files: ["note.md": "[Run](run.fileloc)", "run.fileloc": "elsewhere"])
      var shown: URL?
      window.model.navigator.otherApps.showInFinder = { shown = $0 }
      try await window.clickLink("Run")
      try await window.wait { shown?.lastPathComponent == "run.fileloc" }
    }

    @Test
    func `a link outside the folder asks for another window`() async throws {
      let outside = try await TestWindow(folderName: "Elsewhere")
      let link = outside.folder.appending(path: "note.md").absoluteString
      let window = try await TestWindow(files: ["note.md": "[Out](\(link))"])
      var asked: OpenFolders.Window?
      window.model.navigator.openWindow = { other, _ in asked = other }
      try await window.clickLink("Out")
      try await window.wait { asked?.state.selection?.lastPathComponent == "note.md" }
    }
  }

  @MainActor
  struct Pointing {
    @Test
    func `the status bar says where the link pointed at goes`() async throws {
      let window = try await TestWindow(files: ["note.md": "[Other](other.md)", "other.md": "# Other"])
      try await window.pointAtLink("Other")
      try await window.wait { window.model.navigator.statusLine?.text == "other.md" }
    }
  }

  @MainActor
  struct BackAndForward {
    @Test
    func `Back returns to the place he left`() async throws {
      let window = try await TestWindow(files: ["note.md": "\(longText)\n\n[Other](other.md)", "other.md": "# Other"])
      try await window.run("window.scrollTo(0, 500)")
      try await window.clickLink("Other")
      try await window.waitForPage("document.querySelector('h1')?.textContent", toBe: "Other")
      try await window.wait { (try? window.isEnabled("Back")) == true }
      try window.click("Back")
      try await window.waitForPage("window.scrollY", toBe: "500")
    }

    @Test
    func `Forward goes on again`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "other.md": "# Other"])
      try await window.select("other.md")
      window.model.navigator.go(.back)
      try await window.waitForPage("document.querySelector('h1')?.textContent", toBe: "Note")
      try await window.wait { (try? window.isEnabled("Forward")) == true }
      try window.click("Forward")
      try await window.waitForPage("document.querySelector('h1')?.textContent", toBe: "Other")
    }

    @Test
    func `a file that's gone is said, and forgotten`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "other.md": "# Other"])
      try await window.select("other.md")
      try FileManager.default.removeItem(at: window.folder.appending(path: "note.md"))
      window.model.navigator.go(.back)
      #expect(window.model.navigator.statusLine?.text == "Can’t find “note.md”")
    }

    @Test
    func `a new window has nowhere to go back to`() async throws {
      let window = try await TestWindow()
      #expect(try !window.isEnabled("Back"))
    }
  }

  @MainActor
  struct Path {
    @Test
    func `opening the folder in the path shows the folder`() async throws {
      let window = try await TestWindow()
      window.model.navigator.didOpen(window.folder)
      #expect(window.model.selectedItem == nil)
    }
  }

  // MARK: Private

  private static let longText = Array(repeating: "A line of text to scroll past.", count: 80).joined(separator: "\n\n")

  private static func isOnScreen(_ element: String) -> String {
    "document.querySelector('\(element)').getBoundingClientRect().top < window.innerHeight"
  }

}
