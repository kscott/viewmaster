import Foundation

/// What one folder holds once read: its items, or why the sidebar can't list it.
public enum FolderContents: Equatable, Sendable {
  /// Everything in it, hidden items included, in the sidebar's order; empty for an empty folder.
  case items([FolderItem])

  /// The folder couldn't be read; `reason` is a sentence for the window.
  case unreadable(reason: String)

  /// A symlink leading back to a folder above it, named; never listed, so the tree stays finite.
  case loop(ancestorName: String)

  /// Git's own folder, or one inside it: never read (spec 010, FR-008).
  case closed

  // MARK: Public

  /// Everything in it; none for a folder that couldn't be listed.
  public var items: [FolderItem] {
    switch self {
    case .items(let items): items
    case .unreadable,
         .loop,
         .closed: []
    }
  }
}
