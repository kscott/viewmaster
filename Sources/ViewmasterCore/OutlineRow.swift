import Foundation

/// One line of the sidebar outline: an item at its depth, or a note in place of a folder's items.
public struct OutlineRow: Equatable, Hashable, Identifiable, Sendable {

  // MARK: Lifecycle

  public init(item: FolderItem, depth: Int, isExpanded: Bool, marker: Marker) {
    content = .item(item, isExpanded: isExpanded, marker: marker)
    self.depth = depth
  }

  public init(note: String, in folder: URL, depth: Int) {
    content = .note(note, folder: folder)
    self.depth = depth
  }

  // MARK: Public

  /// What a row shows at its trailing edge, saying whether it opens.
  public enum Marker: Equatable, Hashable, Sendable {
    /// A file, or an empty folder: nothing to open.
    case none

    /// A folder with something in it: it opens.
    case chevron

    /// A folder that can't be read: it doesn't open; the pane says why.
    case cannotRead

    /// A folder that loops back to one that holds it, named: it doesn't open.
    case loop(targetName: String)
  }

  public enum Content: Equatable, Hashable, Sendable {
    case item(FolderItem, isExpanded: Bool, marker: Marker)

    /// "Empty folder", for an empty opened folder.
    case note(String, folder: URL)
  }

  public let content: Content

  /// How many folders deep; the opened folder's own items are 0.
  public let depth: Int

  /// The item on this row; nil for a note.
  public var item: FolderItem? {
    switch content {
    case .item(let item, _, _): item
    case .note: nil
    }
  }

  /// Whether this row is a folder showing its contents.
  public var isExpanded: Bool {
    switch content {
    case .item(_, let isExpanded, _): isExpanded
    case .note: false
    }
  }

  /// The trailing marker; none for a note.
  public var marker: Marker {
    switch content {
    case .item(_, _, let marker): marker
    case .note: .none
    }
  }

  /// Whether this row opens: only a folder with a chevron.
  public var canExpand: Bool {
    marker == .chevron
  }

  /// Stable across refreshes: the item's path, or its folder's path for a note.
  public var id: String {
    switch content {
    case .item(let item, _, _): item.url.path
    case .note(_, let folder): "\(folder.path)\u{0}note"
    }
  }

}
