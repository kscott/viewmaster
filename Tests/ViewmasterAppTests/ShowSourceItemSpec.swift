import AppKit
import Testing
@testable import ViewmasterApp

extension ViewmasterAppSpec {

  @MainActor
  struct Source {
    @Test
    func `a note's source shows, and hides again`() async throws {
      let app = try await TestApp.showingNote()
      try await app.choose("Show Source")
      try await app.wait { try app.model.isShowingSource && app.model.canToggleSource }
      try await app.choose("Hide Source")
      try await app.wait { try !app.model.isShowingSource && app.model.canToggleSource }
    }
  }

}
