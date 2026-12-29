import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

extension ViewmasterAppSpec {

  @MainActor
  struct Size {
    @Test
    func `the items change the text's size and put it back`() async throws {
      let app = try await TestApp.showingNote()
      try await app.choose("Make Text Bigger")
      try await app.wait { try app.model.textSize.percent > TextSize.normal.percent }
      try await app.choose("Make Text Smaller")
      try await app.wait { try app.model.textSize == .normal }
    }

    @Test
    func `text at its normal size has no Actual Size to go to`() async throws {
      let app = try await TestApp.showingNote()
      #expect(try !app.isEnabled("Actual Size"))
    }
  }

}
