import Foundation

/// Decides what one batch of changes on disk means for a window: which folders it has read to
/// read again, and whether what the pane shows changed (FR-010, US3).
public struct DiskChanges: Equatable, Sendable {

  // MARK: Lifecycle

  /// `paths` as the watcher reports them, spelled under `watchedRoot`: the opened folder's
  /// canonical path (`FolderReader.canonicalURL`). Paths outside it are ignored.
  public init(paths: [String], watchedRoot: URL, tree: FolderTree, selection: URL?) {
    let changed = paths.compactMap { Self.url(for: $0, watchedRoot: watchedRoot, root: tree.root) }

    foldersToReread = Self.unique(changed.flatMap { [$0, $0.deletingLastPathComponent()] })
      .filter { tree.contents(of: $0) != nil }

    let shown = FolderTree.key(selection ?? tree.root)
    isPaneAffected = changed.contains { Self.affects(shown: shown, changed: $0) }
  }

  // MARK: Public

  /// Folders already read whose listing may have changed: each changed item's own folder, and
  /// the changed item itself when it's a folder that's been read.
  public let foldersToReread: [URL]

  /// Whether the pane's item changed: the shown file itself, anything directly inside the shown
  /// folder (its README, or its counts), or a folder above it.
  public let isPaneAffected: Bool

  // MARK: Private

  /// `path` re-spelled under the window's `root`, or nil when it's outside the watched folder.
  /// The watched path is used as given: standardizing it would drop `/private` from a folder
  /// that exists, and FSEvents keeps it.
  private static func url(for path: String, watchedRoot: URL, root: URL) -> URL? {
    let watched = watchedRoot.path
    if path == watched {
      return root
    }

    guard path.hasPrefix(watched + "/") else {
      return nil
    }

    return root.appendingPathComponent(String(path.dropFirst(watched.count + 1)))
  }

  private static func affects(shown: String, changed: URL) -> Bool {
    let changedKey = FolderTree.key(changed)
    return changedKey == shown
      || FolderTree.key(changed.deletingLastPathComponent()) == shown
      || shown.hasPrefix(changedKey + "/")
  }

  /// In first-seen order, one per location.
  private static func unique(_ urls: [URL]) -> [URL] {
    var seen = Set<String>()
    return urls.filter { seen.insert(FolderTree.key($0)).inserted }
  }

}
