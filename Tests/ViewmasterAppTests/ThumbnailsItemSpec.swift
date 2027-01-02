import AppKit
import Testing
@testable import ViewmasterApp

extension ViewmasterAppSpec {

  @MainActor
  struct Thumbnails {

    // MARK: Internal

    @Test
    func `the command is dimmed on a note`() async throws {
      let app = try await showingPDF()
      try await app.show("note.md")
      try await app.wait { try !app.isEnabled("Show Thumbnails") }
    }

    @Test
    func `on a PDF it shows them, and then hides them`() async throws {
      let app = try await showingPDF()
      try await app.choose("Show Thumbnails")
      try await app.wait { try app.model.state.showsThumbnails }
      try await app.choose("Hide Thumbnails")
      try await app.wait { try !app.model.state.showsThumbnails }
    }

    @Test
    func `Preview's shortcut shows them, and hides them again`() async throws {
      let app = try await showingPDF()
      try app.press("2", with: .option)
      try await app.wait { try app.model.state.showsThumbnails }
      try app.press("2", with: .option)
      try await app.wait { try !app.model.state.showsThumbnails }
    }

    @Test
    func `Show Source is dimmed on a PDF`() async throws {
      let app = try await showingPDF()
      try await app.wait { try !app.isEnabled("Show Source") }
    }

    // MARK: Private

    private func showingPDF() async throws -> TestApp {
      let app = try await TestApp.showingNote()
      try SamplePDF.numbered(3).write(to: app.folder.file("report.pdf"))
      try await app.show("report.pdf")
      try await app.wait { try app.isEnabled("Show Thumbnails") }
      return app
    }

  }

}
