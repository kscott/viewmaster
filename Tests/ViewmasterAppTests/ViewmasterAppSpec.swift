import AppKit
import Testing
@testable import ViewmasterApp

/// The running app's menus. Each file of menu items has its tests in an extension of this one, so they
/// all take turns with the one app.
@Suite(.oneAtATime)
@MainActor
struct ViewmasterAppSpec {

  @MainActor
  struct AppMenu {
    @Test
    func `Check for Updates… is dimmed while a check is running`() async throws {
      let app = try await TestApp.showingNote()
      defer { app.mac.updater.canCheck = false }
      app.mac.updates.start(info: ["SUFeedURL": "https://example.com/appcast.xml", "SUPublicEDKey": "key"])
      app.mac.updater.canCheck = true
      try await app.wait { try app.isEnabled("Check for Updates…") }
      app.mac.updater.canCheck = false
      try await app.wait { try !app.isEnabled("Check for Updates…") }
    }

    @Test
    func `Check for Updates… checks`() async throws {
      let app = try await TestApp.showingNote()
      defer { app.mac.updater.canCheck = false }
      app.mac.updates.start(info: ["SUFeedURL": "https://example.com/appcast.xml", "SUPublicEDKey": "key"])
      app.mac.updater.canCheck = true
      try await app.choose("Check for Updates…")
      try await app.wait { app.mac.updater.checks.last == .asked }
    }
  }

  @MainActor
  struct FileMenu {
    @Test
    func `Open… asks what to open`() async throws {
      let app = try await TestApp.showingNote()
      let count = app.mac.dialogs.count
      try await app.choose("Open…")
      try await app.wait { app.mac.dialogs.count == count + 1 }
      try #require(app.mac.dialogs.last).answer([])
    }

    @Test
    func `Open Recent lists the folder opened`() async throws {
      let app = try await TestApp.showingNote()
      app.mac.recentFolders.note(app.folder.url)
      try await app.wait { try app.item("Open Recent")?.submenu?.items.first?.title == "Notes" }
    }

    @Test
    func `choosing a recent folder opens a window on it`() async throws {
      let app = try await TestApp.showingNote()
      let other = try TestFolder(named: "Recent One")
      app.mac.recentFolders.note(other.url)
      try await app.choose("Recent One")
      try await app.wait { app.mac.controllers.last?.model.folder?.lastPathComponent == "Recent One" }
      app.mac.controllers.last?.close()
    }

    @Test
    func `Clear Menu empties it, and then is dimmed`() async throws {
      let app = try await TestApp.showingNote()
      app.mac.recentFolders.note(app.folder.url)
      try await app.choose("Clear Menu")
      try await app.wait { try !app.isEnabled("Clear Menu") }
    }
  }

  @MainActor
  struct Sidebar {

    // MARK: Internal

    @Test
    func `Hide Sidebar hides it, and Show Sidebar brings it back`() async throws {
      let app = try await TestApp.showingNote()
      let width = try sidebarWidth(in: app)
      try #require(width > 100)
      try await app.choose("Hide Sidebar")
      try await app.wait { try sidebarWidth(in: app) == 0 }
      try await app.choose("Show Sidebar")
      try await app.wait { try sidebarWidth(in: app) == width }
    }

    // MARK: Private

    /// How much of the sidebar can be seen, once it has stopped sliding.
    private func sidebarWidth(in app: TestApp) throws -> Double {
      let outline = try app.window.views(SidebarOutlineView.self).first
      return outline.map { $0.isHiddenOrHasHiddenAncestor ? 0 : $0.visibleRect.width } ?? 0
    }

  }

}
