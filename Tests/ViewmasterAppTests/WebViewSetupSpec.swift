import Testing
import ViewmasterCore
import WebKit
@testable import ViewmasterApp

@Suite(.oneAtATime)
struct WebViewSetupSpec {
  @MainActor
  struct SavedByPages {
    @Test
    func `what HTML pages save is in memory only`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<p>Page"])
      #expect(try !pane.page.configuration.websiteDataStore.isPersistent)
    }

    @Test
    func `another HTML page finds it, as in a browser`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<p>Page", "note.md": "# Note", "other.html": "<p>Other"])
      try await pane.run("localStorage.setItem('tab', 'second')")
      try await pane.select("note.md")
      try await pane.select("other.html")
      #expect(try await pane.ask("localStorage.getItem('tab')") == "second")
    }
  }
}
