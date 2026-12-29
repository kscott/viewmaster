import AppKit
import Testing
@testable import ViewmasterApp

@Suite(.oneAtATime)
struct SidebarOutlineControllerSpec {

  @MainActor
  struct Clicks {
    @Test
    func `a click on a note shows it`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "other.md": "# Other"])
      try await window.clickRow("other.md")
      try await window.waitForPage("document.querySelector('h1')?.textContent", toBe: "Other")
    }

    @Test
    func `the file showing is the row selected`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "other.md": "# Other"])
      try await window.select("other.md")
      try await window.wait { window.selectedRow == "other.md" }
    }

    @Test
    func `with the folder itself showing, no row is selected`() async throws {
      let window = try await TestWindow()
      window.model.navigator.didOpen(window.folder)
      try await window.wait { window.selectedRow == nil }
    }

    @Test
    func `the first click in a window behind counts`() async throws {
      let window = try await TestWindow()
      #expect(try window.outline.acceptsFirstMouse(for: nil))
    }
  }

  @MainActor
  struct Folders {
    @Test
    func `a folder's disclosure opens it, and closes it`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "Inside/deep.md": "# Deep"])
      try await window.wait { window.rowNames.contains("Inside") }
      try window.outline.expandItem(window.rowItem("Inside"))
      try await window.wait { window.rowNames.contains("deep.md") }
      try window.outline.collapseItem(window.rowItem("Inside"))
      try await window.wait { !window.rowNames.contains("deep.md") }
    }

    @Test
    func `the left arrow closes the folder showing`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "Inside/deep.md": "# Deep"])
      try await window.wait { window.rowNames.contains("Inside") }
      try await window.clickRow("Inside")
      try window.pressInSidebar(keyCode: 124)
      try await window.wait { window.rowNames.contains("deep.md") }
      try window.pressInSidebar(keyCode: 123)
      try await window.wait { !window.rowNames.contains("deep.md") }
    }

    @Test
    func `with its last file gone, the folder says it's empty`() async throws {
      let window = try await TestWindow()
      try FileManager.default.removeItem(at: window.folder.appending(path: "note.md"))
      try await window.wait { window.rowNames.contains("Empty folder") }
    }
  }

  @MainActor
  struct Keys {
    @Test
    func `the down arrow shows the next note`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "other.md": "# Other"])
      try window.pressInSidebar(keyCode: 125)
      try await window.waitForPage("document.querySelector('h1')?.textContent", toBe: "Other")
    }

    @Test
    func `another key leaves the page as it is`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "other.md": "# Other"])
      try window.pressInSidebar(keyCode: 115)
      #expect(window.model.selectedItem?.url.lastPathComponent == "note.md")
    }
  }

  @MainActor
  struct Colors {

    // MARK: Internal

    @Test
    func `a new accent color colors the icons again`() async throws {
      let window = try await TestWindow()
      try icon(in: window).contentTintColor = .black
      NotificationCenter.default.post(name: NSColor.systemColorsDidChangeNotification, object: nil)
      #expect(try icon(in: window).contentTintColor?.shown == NSColor.sidebarAccent(.github).shown)
    }

    // MARK: Private

    private func icon(in window: TestWindow) throws -> NSImageView {
      let cell = try window.outline.view(atColumn: 0, row: 1, makeIfNecessary: true) as? NSTableCellView
      return try #require(cell?.imageView)
    }

  }

}
