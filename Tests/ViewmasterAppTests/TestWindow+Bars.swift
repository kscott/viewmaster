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

  func waitForCount(_ count: String) async throws {
    do {
      try await wait { countShown == count }
    } catch {
      Issue.record("The find bar says “\(countShown ?? "nothing: it's closed")”, not “\(count)”.")
    }
  }

  func waitForStatus(_ text: String) async throws {
    do {
      try await wait { window.statusBarTexts.contains(text) }
    } catch {
      Issue.record("The status bar says \(window.statusBarTexts), not “\(text)”.")
    }
  }

}
