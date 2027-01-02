import Foundation
import ViewmasterCore

/// Keeps a window's PDF showing for a moment while its file can't be read, perhaps half-written, and has the
/// file tried again (spec 012, FR-015). Core says for how long.
@MainActor
final class PageKeeper {

  // MARK: Internal

  /// Whether what's `showing` stays in place of `next`, made from the same file; `retry` is then called soon.
  func keeps(_ showing: PaneContent, over next: PaneContent, retry: @escaping @MainActor () -> Void) -> Bool {
    switch lastGoodPage.answer(to: next, showing: showing, at: .now) {
    case .show:
      return false

    case .keep(let delay):
      waiting = Task {
        try? await Task.sleep(for: delay)

        if !Task.isCancelled {
          retry()
        }
      }

      return true
    }
  }

  /// The file is being read again anyway.
  func cancelRetry() {
    waiting?.cancel()
  }

  /// He went to another document.
  func reset() {
    lastGoodPage = LastGoodPage()
  }

  // MARK: Private

  private var lastGoodPage = LastGoodPage()
  private var waiting: Task<Void, Never>?

}
