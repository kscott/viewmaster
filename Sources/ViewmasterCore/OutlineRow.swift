import Foundation

/// One line of the sidebar outline: the opened folder's own row, an item at its depth, or a note
/// in place of a folder's items.
public struct OutlineRow: Equatable, Hashable, Identifiable, Sendable {

  // MARK: Lifecycle

  /// The opened folder's own row, holding the tree; selecting it shows the folder's page.
  public init(folder: URL) {
    content = .folder(folder)
    depth = 0
  }

  public init(item: FolderItem, depth: Int, isExpanded: Bool, marker: Marker) {
    content = .item(item, isExpanded: isExpanded, marker: marker)
    self.depth = depth
  }

  public init(note: String, in folder: URL, depth: Int) {
    content = .note(note, folder: folder)
    self.depth = depth
  }

  // MARK: Public

  /// What says whether a row opens: the outline's disclosure at the leading edge, or a padlock or
  /// U-turn at the trailing edge.
  public enum Marker: Equatable, Hashable, Sendable {
    /// A file, or an empty folder: nothing to open.
    case none

    /// A folder with something in it: it opens, with the outline's own disclosure.
    case chevron

    /// A folder that can't be read: it doesn't open; the pane says why.
    case cannotRead

    /// A folder that loops back to one that holds it, named: it doesn't open.
    case loop(targetName: String)

    /// Git's own: it's dimmed, and can't even be selected (Ken, 2026-12-30).
    case closed
  }

  public enum Content: Equatable, Hashable, Sendable {
    /// The opened folder itself.
    case folder(URL)

    case item(FolderItem, isExpanded: Bool, marker: Marker)

    /// "Empty folder", for an empty opened folder.
    case note(String, folder: URL)
  }

  public let content: Content

  /// How many folders deep: the folder row is 0, the opened folder's own items 1.
  public let depth: Int

  /// The item on this row; nil for the folder row and a note.
  public var item: FolderItem? {
    switch content {
    case .item(let item, _, _): item
    case .folder,
         .note: nil
    }
  }

  /// Whether this is the opened folder's own row.
  public var isFolderRow: Bool {
    switch content {
    case .folder: true
    case .item,
         .note: false
    }
  }

  /// Whether this row is a folder showing its contents; the folder row always is.
  public var isExpanded: Bool {
    switch content {
    case .folder: true
    case .item(_, let isExpanded, _): isExpanded
    case .note: false
    }
  }

  /// The marker; none for the folder row and a note.
  public var marker: Marker {
    switch content {
    case .item(_, _, let marker): marker
    case .folder,
         .note: .none
    }
  }

  /// Whether this row opens: only a folder with a chevron.
  public var canExpand: Bool {
    marker == .chevron
  }

  /// Whether a click or an arrow key can land on this row: not on a note, or on git's own.
  public var canSelect: Bool {
    switch content {
    case .folder: true
    case .item(_, _, let marker): marker != .closed
    case .note: false
    }
  }

  /// Whether rows can sit under this one: the folder row, or a folder that opens.
  public var canHoldRows: Bool {
    isFolderRow || canExpand
  }

  /// Stable across refreshes: the item's path, the opened folder's for the folder row, or its
  /// folder's path for a note.
  public var id: String {
    switch content {
    case .folder(let folder): folder.path
    case .item(let item, _, _): item.url.path
    case .note(_, let folder): "\(folder.path)\u{0}note"
    }
  }

}
