/// How a search in the page matches text. Every search starts from the defaults, and goes back to
/// them when the find bar closes, so a forgotten option can't hide text that's there (FR-013).
public struct FindOptions: Equatable, Sendable {

  // MARK: Lifecycle

  public init(ignoresCase: Bool = true, wrapsAround: Bool = true, match: Match = .contains) {
    self.ignoresCase = ignoresCase
    self.wrapsAround = wrapsAround
    self.match = match
  }

  // MARK: Public

  /// Where in a word the search text may be.
  public enum Match: CaseIterable, Sendable {
    case contains
    case startsWith
    case fullWord
  }

  public var ignoresCase: Bool

  /// Whether stepping past the last match goes on from the first, and the other way round.
  public var wrapsAround: Bool

  public var match: Match

}
