import AppKit
import Testing
@testable import ViewmasterApp

/// What a `TestWindow` says in the status bar and the find bar, read from the screen.
extension TestWindow {

  /// The find bar's "1 of 3", as drawn; nil while the bar is closed.
  var countShown: String? {
    let row = searchField?.superview as? NSStackView
    return row?.arrangedSubviews.lazy
      .compactMap { $0 as? NSTextField }
      .first { !($0 is NSSearchField) }?
      .stringValue
  }

  func waitForCount(_ count: String, sourceLocation: SourceLocation = #_sourceLocation) async throws {
    let problem = { "The find bar says “\(self.countShown ?? "nothing: it's closed")”, not “\(count)”." }
    try await Wait.until(sourceLocation: sourceLocation, problem: problem) { countShown == count }
  }

  func waitForStatus(_ text: String, sourceLocation: SourceLocation = #_sourceLocation) async throws {
    let problem = { "The status bar says \(self.window.statusBarTexts), not “\(text)”." }
    try await Wait.until(sourceLocation: sourceLocation, problem: problem) { window.statusBarTexts.contains(text) }
  }

}
