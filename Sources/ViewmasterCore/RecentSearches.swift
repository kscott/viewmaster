/// A window's earlier searches, each once, the latest first (FR-012).
public struct RecentSearches: Equatable, Sendable {

  // MARK: Lifecycle

  public init() { }

  // MARK: Public

  /// As many as AppKit's own search field keeps.
  public static let limit = 50

  public private(set) var texts = [String]()

  /// Puts `text` first. One that differs only in case is the same search, listed as last typed.
  public mutating func add(_ text: String) {
    guard !text.isEmpty else {
      return
    }

    let others = texts.filter { $0.lowercased() != text.lowercased() }
    texts = Array(([text] + others).prefix(Self.limit))
  }

  public mutating func clear() {
    texts = []
  }

}
