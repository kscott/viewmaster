import Foundation

// MARK: - LastGoodPage

/// How long a PDF stays when its file can't be read any more: another app may only be halfway through saving it
/// (spec 012, FR-015).
public struct LastGoodPage: Equatable, Sendable {

  // MARK: Lifecycle

  public init() { }

  // MARK: Public

  public enum Answer: Equatable, Sendable {
    case show
    case keep(tryAgainAfter: Duration)
  }

  /// What to do with `next`, made from the same file as what's `showing`.
  public mutating func answer(to next: PaneContent, showing: PaneContent, at now: Date) -> Answer {
    guard showing.isPDF, next.mayBeHalfWritten else {
      failedAt = nil
      return .show
    }

    let failedAt = failedAt ?? now
    self.failedAt = failedAt

    guard now.timeIntervalSince(failedAt) < Self.patience else {
      self.failedAt = nil
      return .show
    }

    return .keep(tryAgainAfter: Self.retryDelay)
  }

  // MARK: Private

  private static let patience: TimeInterval = 3
  private static let retryDelay = Duration.milliseconds(500)

  /// When the file was first found unreadable; nil while it isn't.
  private var failedAt: Date?

}

extension PaneContent {
  fileprivate var isPDF: Bool {
    switch self {
    case .page(let page):
      page.drawing == .pdf
    default:
      false
    }
  }

  /// What a file being saved can look like for a moment. One that's gone, or too big, isn't that.
  fileprivate var mayBeHalfWritten: Bool {
    guard case .problem(let problem) = self else {
      return false
    }

    switch problem.kind {
    case .unreadable,
         .empty: return true
    case .missing,
         .folderMissing,
         .tooBig,
         .themeMissing,
         .pageStopped,
         .gitFile: return false
    }
  }
}
