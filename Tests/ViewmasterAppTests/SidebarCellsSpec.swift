import AppKit
import Testing
@testable import ViewmasterApp

// MARK: - SidebarCellsSpec

@Suite(.oneAtATime)
struct SidebarCellsSpec {
  @MainActor
  struct Heading {
    @Test
    func `a folder name too long for the sidebar opens, and heads it`() async throws {
      let name = "a folder with a very long name indeed"
      let window = try await TestWindow(folderName: name)
      let heading = try #require(window.views(NSOutlineView.self).first?.view(atColumn: 0, row: 0, makeIfNecessary: true))
      #expect(heading.subviews.compactMap { ($0 as? NSTextField)?.stringValue } == [name])
    }
  }

  @MainActor
  struct Markers {
    @Test
    func `a folder that can't be read has a padlock that says why`() async throws {
      let window = try await TestWindow()
      let locked = window.folder.appending(path: "Locked")
      try FileManager.default.createDirectory(at: locked, withIntermediateDirectories: false)
      try FileManager.default.setAttributes([.posixPermissions: 0], ofItemAtPath: locked.path)
      defer { try? FileManager.default.setAttributes([.posixPermissions: 0o700], ofItemAtPath: locked.path) }
      try await window.wait { window.tips(inRow: "Locked") == ["Can’t be read; select it to see why."] }
    }

    @Test
    func `a link back to the folder says where it leads`() async throws {
      let window = try await TestWindow()
      try window.link("Loop", to: window.folder)
      try await window.wait { window.tips(inRow: "Loop") == ["Links to “Notes”, which holds it"] }
    }
  }

  @MainActor
  struct Dimming {
    @Test
    func `git's folder is dimmed, icon and name`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", ".git/config": "[core]", ".drafts/idea.md": ""])
      window.model.toggleHiddenItems()
      try await window.wait { window.rowNames.contains(".git") }
      #expect(window.colors(inRow: ".git") == [.secondaryLabelColor, .tertiaryLabelColor])
    }

    /// In the sidebar AppKit draws a disabled name in white, whatever its color, though not when a test
    /// has it draw itself.
    @Test
    func `git's folder keeps its name's field enabled, so the gray is drawn`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", ".git/config": "[core]"])
      window.model.toggleHiddenItems()
      try await window.wait { window.rowNames.contains(".git") }
      #expect(window.textField(inRow: ".git")?.isEnabled == true)
    }

    @Test
    func `another hidden folder looks like any other`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "Inside/deep.md": "", ".drafts/idea.md": ""])
      window.model.toggleHiddenItems()
      try await window.wait { window.rowNames.contains(".drafts") }
      #expect(window.colors(inRow: ".drafts").map(\.?.shown) == window.colors(inRow: "Inside").map(\.?.shown))
    }

    @Test
    func `VoiceOver says git's folder is dimmed`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", ".git/config": "[core]"])
      window.model.toggleHiddenItems()
      try await window.wait { window.rowNames.contains(".git") }
      #expect(window.textField(inRow: ".git")?.isAccessibilityEnabled() == false)
    }
  }

  @MainActor
  struct Badges {
    @Test
    func `a link's icon has a badge, and a note's has none`() async throws {
      let window = try await TestWindow()
      try window.link("alias.md", to: window.folder.appending(path: "note.md"))
      try await window.wait { window.badge(inRow: "alias.md")?.isHidden == false }
      #expect(window.badge(inRow: "note.md")?.isHidden == true)
    }

    /// AppKit gives a row this background when it's selected in the window in use.
    @Test
    func `the badge is drawn another way when its row is selected`() async throws {
      let window = try await TestWindow()
      try window.link("alias.md", to: window.folder.appending(path: "note.md"))
      try await window.wait { window.badge(inRow: "alias.md") != nil }
      let badge = try #require(window.badge(inRow: "alias.md"))
      let cell = try #require(badge.superview as? NSTableCellView)
      let plain = try badge.drawing
      cell.backgroundStyle = .emphasized
      #expect(try badge.drawing != plain)
    }
  }
}

extension TestWindow {

  // MARK: Fileprivate

  fileprivate func link(_ name: String, to target: URL) throws {
    try FileManager.default.createSymbolicLink(at: folder.appending(path: name), withDestinationURL: target)
  }

  fileprivate func tips(inRow name: String) -> [String] {
    cell(name)?.subviews.compactMap(\.toolTip) ?? []
  }

  fileprivate func badge(inRow name: String) -> LinkBadgeView? {
    cell(name)?.subviews.lazy.compactMap { $0 as? LinkBadgeView }.first
  }

  fileprivate func textField(inRow name: String) -> NSTextField? {
    (cell(name) as? NSTableCellView)?.textField
  }

  /// The icon's color, then the name's.
  fileprivate func colors(inRow name: String) -> [NSColor?] {
    [(cell(name) as? NSTableCellView)?.imageView?.contentTintColor, textField(inRow: name)?.textColor]
  }

  // MARK: Private

  private func cell(_ name: String) -> NSView? {
    rowNames.firstIndex(of: name).flatMap { try? outline.view(atColumn: 0, row: $0, makeIfNecessary: true) }
  }

}

extension NSView {
  /// The view as it draws itself.
  fileprivate var drawing: Data? {
    get throws {
      layoutSubtreeIfNeeded()
      let image = try #require(bitmapImageRepForCachingDisplay(in: bounds))
      cacheDisplay(in: bounds, to: image)
      return image.tiffRepresentation
    }
  }
}
