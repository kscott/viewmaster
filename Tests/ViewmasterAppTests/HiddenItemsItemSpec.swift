import AppKit
import Testing
@testable import ViewmasterApp

extension ViewmasterAppSpec {

  @MainActor
  struct HiddenItems {

    // MARK: Internal

    @Test
    func `hidden files show, and hide again`() async throws {
      let app = try await showingNoteBesideHidden()
      try await app.choose("Show Hidden Files")
      try await app.wait { try names(in: app).contains(".hidden.md") }
      try await app.choose("Hide Hidden Files")
      try await app.wait { try !names(in: app).contains(".hidden.md") }
    }

    @Test
    func `Finder's shortcut shows them, and hides them again`() async throws {
      let app = try await showingNoteBesideHidden()
      try app.press(".", with: .shift)
      try await app.wait { try names(in: app).contains(".hidden.md") }
      try app.press(".", with: .shift)
      try await app.wait { try !names(in: app).contains(".hidden.md") }
    }

    // MARK: Private

    private func showingNoteBesideHidden() async throws -> TestApp {
      let app = try await TestApp.showingNote()
      try Data("# Hidden".utf8).write(to: app.folder.file(".hidden.md"))
      return app
    }

    private func names(in app: TestApp) throws -> [String] {
      try app.model.rows.compactMap(\.item?.name)
    }

  }

}
