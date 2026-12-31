# Core API: HTML files

```swift
public enum PageContents: Equatable, Sendable {
  case built(html: String, fragment: String)
  case file(version: String, script: String)

  /// What it takes to go from the page showing to the next.
  public enum Change: Equatable, Sendable { case none, update(fragment: String), load }
}

extension RenderedPage {
  public let contents: PageContents
  public func change(from shown: RenderedPage?) -> PageContents.Change
}

/// Where a page wants to go, and whether it may.
public struct PageMove: Equatable, Sendable {
  public init(to address: URL, from page: URL, isInFrame: Bool, isHis: Bool)
  public enum Answer: Equatable, Sendable { case goAhead, jump, follow, refuse }
  public var answer: Answer { get }
}

/// The last thing he did in a page, and whether a move the page makes is his doing.
public struct PageAction: Equatable, Sendable {
  public init(at time: Date, menuOn link: URL?, from place: PageOffset?)
  public let place: PageOffset?
  public func led(to address: URL, at now: Date) -> Bool
}

extension FileKind { case webPage }
extension PageSizing { case page }
extension WindowState { public var pageZoom: TextSize? }
```

- An empty file is `.problem(.empty)`; one too big is `.problem(.tooBig)`, as for any file.
- The page is never decoded by Core. Its source is: UTF-8, then the encoding the file names, then Windows Latin 1, as
  browsers do.
