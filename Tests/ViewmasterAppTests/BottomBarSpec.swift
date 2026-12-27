import AppKit
import Testing
@testable import ViewmasterApp

extension ViewmasterAppSpec {

  @MainActor
  struct Bars {
    @Test(arguments: ["Path Bar", "Status Bar"])
    func `each bar hides, and shows again`(bar: String) async throws {
      let app = try await TestApp.showingNote()
      try await app.choose("Hide \(bar)")
      try await app.wait { try app.item("Show \(bar)") != nil }
      try await app.choose("Show \(bar)")
      try await app.wait { try app.item("Hide \(bar)") != nil }
    }
  }

}
