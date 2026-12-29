import AppKit
import Observation

/// The search text Mac apps share, observable so Edit > Find knows whether there's any
/// (FR-008, research R8).
@MainActor
@Observable
final class FindPasteboard {

  // MARK: Lifecycle

  /// Another app can change the text only while it's the active one, so it's read again on the way back.
  init(board: NSPasteboard = NSPasteboard(name: .find)) {
    self.board = board
    refresh()

    NotificationCenter.default.addObserver(
      forName: NSApplication.didBecomeActiveNotification,
      object: nil,
      queue: .main,
    ) { [weak self] _ in
      MainActor.assumeIsolated { self?.refresh() }
    }
  }

  // MARK: Internal

  private(set) var text = ""

  /// An emptied search field leaves the last search in place, as other apps do.
  func share(_ text: String) {
    guard !text.isEmpty else {
      return
    }

    board.clearContents()
    board.setString(text, forType: .string)
    self.text = text
  }

  // MARK: Private

  private let board: NSPasteboard

  private func refresh() {
    text = board.string(forType: .string) ?? ""
  }

}
