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
  struct Badges {
    @Test
    func `a link's icon has a badge, drawn another way on the selected row`() async throws {
      let window = try await TestWindow()
      try window.link("alias.md", to: window.folder.appending(path: "note.md"))
      try await window.wait { window.badge(inRow: "alias.md")?.isHidden == false }
      let badge = try #require(window.badge(inRow: "alias.md"))
      let plain = try badge.drawing
      badge.isOnSelection.toggle()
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
