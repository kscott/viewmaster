# Core API: find in the page

```swift
public struct FindOptions: Equatable, Sendable {
  public enum Match: CaseIterable, Sendable { case contains, startsWith, fullWord }
  public var ignoresCase: Bool
  public var wrapsAround: Bool
  public var match: Match
  public init(ignoresCase: Bool = true, wrapsAround: Bool = true, match: Match = .contains)
}

public struct FindPattern: Equatable, Encodable, Sendable {
  public let source: String
  public let flags: String
  /// Nil when there's no text to look for.
  public init?(text: String, options: FindOptions)
}

public struct FindPosition: Equatable, Sendable {
  public enum Step: Sendable { case next, previous }
  public let count: Int
  public let current: Int?
  public init(count: Int, current: Int?)
  /// Where a search starts. A step with the bar closed goes on from the selected match.
  public init(count: Int, firstOnScreen: Int, selected: Int?, step: Step? = nil)
  public var label: String
  public func moved(_ step: Step, wrappingAround: Bool) -> FindPosition
  public func updated(count: Int) -> FindPosition
}

public struct RecentSearches: Equatable, Sendable {
  public private(set) var texts: [String]
  public mutating func add(_ text: String)
  public mutating func clear()
}

extension PaneContent {
  /// Whether there's a page to look in. Text size (#72) and Print (#73) ask the same.
  public var showsPage: Bool { get }
}
```
