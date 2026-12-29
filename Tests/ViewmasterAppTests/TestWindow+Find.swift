import AppKit
import Testing
@testable import ViewmasterApp

/// What the find tests look at in a `TestWindow`.
extension TestWindow {

  /// The find bar's field; nil while the bar is closed.
  var searchField: NSSearchField? {
    views(NSSearchField.self).first
  }

  /// Whether the find bar's field has the keyboard.
  var isTypingInField: Bool {
    searchField.map { field in (window.firstResponder as? NSView)?.isDescendant(of: field) == true } ?? false
  }

  /// Where each of the toolbar's own controls is.
  var toolbarPlaces: [NSRect] {
    window.toolbar?.items.compactMap(\.view).map { $0.convert($0.bounds, to: nil) } ?? []
  }

  /// ⌘F, then the text typed into the field, until the page has answered.
  func find(_ text: String) async throws {
    finder.open()
    try await wait { isTypingInField }
    try type(text)
    try await wait { !finder.label.isEmpty }
  }

}
