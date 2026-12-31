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
  struct HiddenItems {

    // MARK: Internal

    @Test
    func `hidden items join the sidebar, and leave it`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", ".drafts/idea.md": "# Idea"])
      window.model.toggleHiddenItems()
      try await window.wait { window.rowNames == ["Notes", ".drafts", "note.md"] }
      window.model.toggleHiddenItems()
      try await window.wait { window.rowNames == ["Notes", "note.md"] }
    }

    @Test
    func `hiding them leaves a hidden file's page showing, with no row selected`() async throws {
      let window = try await showingIdea()
      window.model.toggleHiddenItems()
      try await window.wait { window.selectedRow == nil && !window.rowNames.contains(".drafts") }
      #expect(window.model.shownItem?.lastPathComponent == "idea.md")
      try await window.waitForPage("document.querySelector('h1')?.textContent", toBe: "Idea")
    }

    @Test
    func `shown again, its folder is open and its row is selected`() async throws {
      let window = try await showingIdea()
      window.model.toggleHiddenItems()
      try await window.wait { window.selectedRow == nil }
      window.model.toggleHiddenItems()
      try await window.wait { window.selectedRow == "idea.md" }
    }

    @Test
    func `the row at the top stays there when hidden ones come and go above it`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", ".a.md": "", ".b.md": "", ".c.md": ""])
      for number in 100..<200 {
        try window.save("", to: "\(number).md")
      }

      try await window.wait { window.rowNames.count == 102 }
      try window.outline.scroll(NSPoint(x: 0, y: window.outline.rect(ofRow: 40).minY + 5))
      let place = try topRow(in: window)

      window.model.toggleHiddenItems()
      try await window.wait { window.rowNames.count == 105 }
      #expect(try topRow(in: window) == place)

      window.model.toggleHiddenItems()
      try await window.wait { window.rowNames.count == 102 }
      #expect(try topRow(in: window) == place)
    }

    @Test
    func `a click on git's folder changes nothing`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", ".git/config": "[core]"])
      window.model.toggleHiddenItems()
      try await window.pressRow(".git")
      #expect(window.model.selectedItem?.url.lastPathComponent == "note.md")
    }

    @Test
    func `git's folder isn't highlighted when a file handed in leads there`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", ".git/config": "[core]"])
      window.model.toggleHiddenItems()
      try await window.wait { window.selectedRow == "note.md" && window.rowNames.contains(".git") }
      window.model.navigator.didAsk(for: window.folder.appending(path: ".git"), start: .top)
      try await window.wait { window.selectedRow != "note.md" }
      #expect(window.selectedRow == nil)
    }

    // MARK: Private

    /// `.drafts/idea.md` showing, and selected in the sidebar.
    private func showingIdea() async throws -> TestWindow {
      let window = try await TestWindow(files: ["note.md": "# Note", ".drafts/idea.md": "# Idea"])
      window.model.toggleHiddenItems()
      try await window.clickRow(".drafts")
      try await window.clickRow("idea.md")
      try await window.waitForPage("document.querySelector('h1')?.textContent", toBe: "Idea")
      try await window.wait { window.selectedRow == "idea.md" }
      return window
    }

    /// The first row in sight, and how far down the sidebar's top it is.
    private func topRow(in window: TestWindow) throws -> [String] {
      let outline = try window.outline
      let scroll = try #require(outline.enclosingScrollView)
      let top = scroll.contentView.bounds.minY + scroll.contentInsets.top
      let row = try #require((0..<outline.numberOfRows).first { outline.rect(ofRow: $0).maxY > top })
      return [window.rowNames[row], "\((outline.rect(ofRow: row).minY - top).rounded())"]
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
