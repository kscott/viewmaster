# Contract: Core's new and changed API

What `ViewmasterApp` calls. Signatures are the interface; tests are written against these first.

```swift
// OutlineRow.swift (changed)
extension OutlineRow.Content {
  case folder(URL)                       // the opened folder's own row
}
extension OutlineRow {
  public init(folder: URL)               // depth 0
  public var isFolderRow: Bool { get }
}

// Outline.swift (changed)
extension Outline {
  /// The folder row first, then the tree at depth 0 under it, not indented.
  public static func rows(tree: FolderTree, expanded: Set<URL>) -> [OutlineRow]

  /// The folder row selects nil; ⌘-click on it changes nothing.
  public static func clicked(_ row: OutlineRow, state: WindowState, holdingCommand: Bool = false) -> WindowState

  /// A click on the disclosure: opens or closes the folder; the selection stays.
  public static func toggled(_ row: OutlineRow, state: WindowState) -> WindowState

  /// Up from the first tree row selects the folder row; left on an unopened top-level row too.
  public static func key(_ key: OutlineKey, state: WindowState, rows: [OutlineRow]) -> WindowState

  /// The rows directly under `parent` (nil: the folder row and the top level), in order.
  public static func children(of parent: OutlineRow?, in rows: [OutlineRow]) -> [OutlineRow]
}

// WindowTitle.swift (new)
public enum WindowTitle {
  /// "Notes › engineering › sidebars.md"; "Notes" for nil.
  public static func text(root: URL, selection: URL?) -> String
}

// SidebarSymbol.swift (new)
public enum SidebarSymbol {
  /// A system symbol name for the item's icon; "doc" for a kind not on the list.
  public static func name(for item: FolderItem) -> String
}

// PagePlace.swift (new)
public struct PagePlace: Codable, Equatable, Sendable {
  public init(file: URL, offset: Double)  // a negative offset is stored as 0
  public let file: URL
  public let offset: Double
  /// The offset to restore when `file` is this place's file; otherwise nil.
  public func offset(for file: URL?) -> Double?
}

// WindowState.swift (changed)
extension WindowState {
  public var place: PagePlace?            // optional: old stored state still decodes
}

// Theme.swift (changed)
public struct RGBColor: Equatable, Sendable { public let red, green, blue: Double }
public struct ThemeColor: Equatable, Sendable { public let light, dark: RGBColor }
extension Theme {
  public let page: ThemeColor
  public let sidebarTint: Double
  public let accent: ThemeColor           // light and dark (Ken, 2026-12-08)
}
```

## The page script

`viewmaster.js` posts `{ "offset": <number> }` to the `viewmasterScroll` message handler, once
scrolling has stopped for 250 ms. Display only: it changes nothing Apex produced (constitution I).
