import AppKit
import Testing
@testable import ViewmasterApp

extension ViewmasterAppSpec {

  @MainActor
  struct Shortcuts {
    @Test
    func `a shortcut works though its item was dimmed when its menu last opened`() async throws {
      let app = try await TestApp.showingNote()
      let finder = try app.model.finder
      try await app.openFind()
      try await app.wait { try !app.isEnabled("Use Selection for Find") }
      try await app.selectHeading()
      try app.press("e")
      try await app.wait { finder.text == "Note" }
    }
  }

}
