import AppKit
import Testing
@testable import ViewmasterApp

extension ViewmasterAppSpec {

  @MainActor
  struct Go {
    @Test
    func `Back and Forward go along the trail`() async throws {
      let app = try await TestApp.showingNote()
      try await app.show("other.md")
      try await app.choose("Back")
      try await app.wait { try app.model.pageFile?.lastPathComponent == "note.md" }
      try await app.choose("Forward")
      try await app.wait { try app.model.pageFile?.lastPathComponent == "other.md" }
    }
  }

}
