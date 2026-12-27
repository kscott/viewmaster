import AppKit
import Testing
@testable import ViewmasterApp

/// The running app's menus. Each file of menu items has its tests in an extension of this one, so they
/// all take turns with the one app.
@Suite(.serialized)
@MainActor
struct ViewmasterAppSpec {

  @MainActor
  struct AppMenu {
    @Test
    func `updates can't be checked for in a copy that isn't set up for them`() async throws {
      let app = try await TestApp.showingNote()
      #expect(try !app.isEnabled("Check for Updates…"))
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
      let recent = try #require(app.item("Open Recent")?.submenu)
      #expect(recent.items.first?.title == "Notes")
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
    @Test
    func `the item says what it would do`() async throws {
      let app = try await TestApp.showingNote()
      try app.model.didSetSidebarVisible(false)
      try await app.wait { try app.item("Show Sidebar") != nil }
      try app.model.didSetSidebarVisible(true)
      try await app.wait { try app.item("Hide Sidebar") != nil }
    }
  }

}
