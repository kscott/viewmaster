import Foundation

/// One line of the sidebar outline: an item at its depth, or a note under a folder that lists nothing.
public struct OutlineRow: Equatable, Hashable, Identifiable, Sendable {

  // MARK: Lifecycle

  public init(item: FolderItem, depth: Int, isExpanded: Bool) {
    content = .item(item, isExpanded: isExpanded)
    self.depth = depth
  }

  public init(note: String, in folder: URL, depth: Int) {
    content = .note(note, folder: folder)
    self.depth = depth
  }

  // MARK: Public

  public enum Content: Equatable, Hashable, Sendable {
    case item(FolderItem, isExpanded: Bool)

    /// "Empty folder", or why `folder` can't be listed.
    case note(String, folder: URL)
  }

  public let content: Content

  /// How many folders deep; the opened folder's own items are 0.
  public let depth: Int

  /// The item on this row; nil for a note.
  public var item: FolderItem? {
    switch content {
    case .item(let item, _): item
    case .note: nil
    }
  }

  /// Whether this row is a folder showing its contents.
  public var isExpanded: Bool {
    switch content {
    case .item(_, let isExpanded): isExpanded
    case .note: false
    }
  }

  /// Stable across refreshes: the item's path, or its folder's path for a note.
  public var id: String {
    switch content {
    case .item(let item, _): item.url.path
    case .note(_, let folder): "\(folder.path)\u{0}note"
    }
  }

}
