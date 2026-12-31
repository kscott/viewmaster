import Testing
@testable import ViewmasterApp

/// The links in a `TestWindow`'s page.
extension TestWindow {

  // MARK: Internal

  /// Clicks the link with this text, as he does: a script's click leads nowhere (spec 011, FR-006).
  func clickLink(_ text: String) async throws {
    try await #require(finder.script.page).click(text)
  }

  /// Moves the pointer onto the link with this text, as the page sees it.
  func pointAtLink(_ text: String) async throws {
    try await run("\(link(text)).dispatchEvent(new MouseEvent('mouseover', { bubbles: true }))")
  }

  /// Runs a line of JavaScript in the page.
  func run(_ script: String) async throws {
    _ = try await #require(finder.script.page).evaluateJavaScript("\(script); true")
  }

  // MARK: Private

  private func link(_ text: String) -> String {
    "[...document.links].find((link) => link.textContent === '\(text)')"
  }

}
