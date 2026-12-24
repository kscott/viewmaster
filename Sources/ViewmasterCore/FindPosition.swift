/// Which of a search's matches is current, how stepping moves it, and how the find bar says it
/// (FR-004, FR-005).
public struct FindPosition: Equatable, Sendable {

  // MARK: Lifecycle

  /// `current` counts from zero and is kept within the matches there are.
  public init(count: Int, current: Int?) {
    self.count = max(0, count)
    self.current = self.count == 0 ? nil : min(max(0, current ?? 0), self.count - 1)
  }

  /// Where a search starts: the first match on screen, or the last if they're all above it.
  /// A `step` taken with the find bar closed goes on from the match that's selected, if one is.
  public init(count: Int, firstOnScreen: Int, selected: Int?, step: Step? = nil) {
    let start = FindPosition(count: count, current: firstOnScreen)

    self =
      switch (step, selected) {
      case (let step?, let selected?):
        FindPosition(count: count, current: selected).moved(step, wrappingAround: true)
      case (.previous, nil):
        start.moved(.previous, wrappingAround: true)
      case (.next, nil),
           (nil, _):
        start
      }
  }

  // MARK: Public

  /// A step to the match after or before in the page.
  public enum Step: Sendable {
    case next
    case previous
  }

  /// How many matches the page has.
  public let count: Int

  /// The current match, counted from zero; nil only when there are none.
  public let current: Int?

  /// "3 of 5", or "Not found".
  public var label: String {
    if let current {
      "\(current + 1) of \(count)"
    } else {
      "Not found"
    }
  }

  /// One match on or back. Past an end, wrapping goes on from the other one; otherwise it stays.
  public func moved(_ step: Step, wrappingAround: Bool) -> FindPosition {
    guard let current else {
      return self
    }

    let target =
      switch step {
      case .next: current + 1
      case .previous: current - 1
      }

    return FindPosition(count: count, current: wrappingAround ? (target + count) % count : target)
  }

  /// After the same note changed on disk: the current match keeps its number, as far as it can.
  public func updated(count: Int) -> FindPosition {
    FindPosition(count: count, current: current)
  }

}
