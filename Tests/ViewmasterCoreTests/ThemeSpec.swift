import Testing
@testable import ViewmasterCore

enum ThemeSpec {
  struct GitHub {
    @Test
    func `the GitHub theme uses Marked's GitHub stylesheet`() {
      #expect(Theme.github.stylesheet == "github.css")
    }
  }
}
