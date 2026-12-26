# Contract: Core API

Shapes, not final code; the build changed some (`LinkTarget` takes the reader itself, and `Trail` moves with
`go(_:)`). Fields and rules are in [data-model.md](../data-model.md).

```swift
/// What the disk says about one path.
public struct FileFacts: Equatable, Sendable {
  public enum Kind { case folder, note, runnable, other }
  public let url: URL
  public let kind: Kind
}

extension FolderReader {
  /// Nil when nothing is there.
  public func facts(at url: URL) -> FileFacts?
}

/// What clicking a link in a note does.
public enum LinkTarget: Equatable, Sendable {
  case heading(id: String)
  case top
  case show(item: URL?, heading: String?)
  case newWindow(folder: URL, selection: URL?, heading: String?)
  case openInApp(URL)
  case showInFinder(URL)
  case missing(URL)

  /// `link` as the page gave it, `page` the file showing, `root` the opened folder.
  public init(link: URL, page: URL, root: URL, facts: (URL) -> FileFacts?)
}

/// Where a page starts when it's shown.
public enum PageStart: Equatable, Sendable {
  case top
  case place(offset: Double, size: TextSize)
  case heading(id: String)
}

/// What one window has shown, and where in it he is.
public struct Trail: Equatable, Sendable {
  public enum Way { case link, click, arrowKey }

  public init(item: URL?, at time: Date)
  public var canGoBack: Bool { get }
  public var canGoForward: Bool { get }
  public mutating func leave(offset: Double, size: TextSize)
  public mutating func visit(_ item: URL?, by way: Way, at time: Date)
  public mutating func jump(at time: Date)
  public mutating func back() -> Entry?
  public mutating func forward() -> Entry?
}

/// What the status bar shows.
public enum StatusLine: Equatable, Sendable {
  case path([PathPart])
  case link(String)
  case message(String)

  public init?(root: URL?, item: URL?, pointingAt: URL?, message: String?, home: URL)
}
```

## Tests that define it

- **`LinkTarget`**: every row of the trial's table; `..` out of the folder; a root reached through a symlink; a
  note named in different capitals; a hidden note; a link to the file showing, by name and through its folder's
  page; an app inside the folder; an unreadable folder; a name with a real `?`.
- **`Trail`**: back and forward at each end; going somewhere new after going back; the same item twice; notes
  passed with the arrow keys, and one paused at; a jump in the page; the place kept per visit, not per file.
- **`FolderReader.facts`**: each kind through a symlink; a symlink to nothing; a text file with the executable
  permission is `other`.
- **`OpenFolders`**: two windows on one folder each get their own state back; stored data from before this
  still reads.
