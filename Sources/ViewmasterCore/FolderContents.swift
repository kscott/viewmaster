import Foundation

/// What one folder holds once read: its listed items, or why the sidebar can't list it.
public enum FolderContents: Equatable, Sendable {
  /// The items the sidebar lists; empty for an empty folder.
  case items([FolderItem])

  /// The folder couldn't be read; `reason` is a sentence for the window.
  case unreadable(reason: String)

  /// A symlink leading back to a folder above it, named; never listed, so the tree stays finite.
  case loop(ancestorName: String)

  // MARK: Public

  /// The listed items; none for a folder that couldn't be listed.
  public var items: [FolderItem] {
    switch self {
    case .items(let items): items
    case .unreadable,
         .loop: []
    }
  }

  /// The line the sidebar shows in place of the folder's items, if any. Subfolders that are
  /// empty or can't be read don't open, so this shows only for the opened folder itself, and
  /// only when it's empty: one that's gone or can't be read leaves the sidebar empty and the
  /// pane says why (Ken, 2026-12-02).
  public var note: String? {
    switch self {
    case .items(let items): items.isEmpty ? "Empty folder" : nil
    case .unreadable,
         .loop: nil
    }
  }
}
