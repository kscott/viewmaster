import Foundation

/// The part of one opened folder read so far: each loaded folder's contents, keyed by path. It holds
/// hidden items too, so one that's only hidden is never taken for gone; `Outline` leaves them out.
public struct FolderTree: Equatable, Sendable {

  // MARK: Lifecycle

  /// A tree with nothing read yet.
  public init(root: URL) {
    self.root = root
    contentsByPath = [:]
  }

  // MARK: Public

  /// The opened folder.
  public let root: URL

  /// What `folder` holds; nil means it hasn't been read yet.
  public func contents(of folder: URL) -> FolderContents? {
    contentsByPath[Self.key(folder)]
  }

  /// This tree with `folder`'s contents set: on first read and on every change on disk. What was
  /// read inside subfolders it no longer holds is dropped, so a folder made again starts fresh.
  public func replacingContents(of folder: URL, with contents: FolderContents) -> FolderTree {
    let kept = Set(contents.items.map { Self.key($0.url) })
    let dropped = (self.contents(of: folder)?.items ?? [])
      .map { Self.key($0.url) }
      .filter { !kept.contains($0) }

    var tree = self
    tree.contentsByPath = contentsByPath.filter { path, _ in
      !dropped.contains { path == $0 || path.hasPrefix($0 + "/") }
    }

    tree.contentsByPath[Self.key(folder)] = contents
    return tree
  }

  /// This tree with `folder` read from disk. A folder leading back to one above it isn't read.
  public func loading(_ folder: URL, with reader: FolderReader) -> FolderTree {
    replacingContents(of: folder, with: Self.read(folder, under: root, with: reader))
  }

  /// The listed item at `url`, if its folder has been read and lists it.
  public func item(at url: URL) -> FolderItem? {
    let key = Self.key(url)
    return contents(of: url.deletingLastPathComponent())?.items.first { Self.key($0.url) == key }
  }

  /// Where the item at `url` really is, links followed: the target of a link, so the window's
  /// proxy icon is the note itself (Ken, 2026-12-13). `url` itself until its folder is read.
  public func resolvedURL(of url: URL) -> URL {
    item(at: url)?.resolvedURL ?? url
  }

  /// Whether the tree knows `url` is gone: its folder has been listed and doesn't hold it.
  public func isGone(_ url: URL) -> Bool {
    guard case .items(let items) = contents(of: url.deletingLastPathComponent()) else {
      return false
    }

    let key = Self.key(url)
    return !items.contains { Self.key($0.url) == key }
  }

  /// The listed folders holding `url`, outermost first, below the root: what has to be open for
  /// it to show in the sidebar. Spelled as listed, so they match the outline's items.
  public func listedFolders(above url: URL) -> [URL] {
    let rootKey = Self.key(root)
    return Self.ancestors(of: url, under: root)
      .filter { Self.key($0) != rootKey }
      .reversed()
      .compactMap { item(at: $0)?.url }
  }

  /// The outermost of `url` and the folders above it, below the root, that the tree knows is
  /// gone: a note whose folder was deleted names the folder.
  public func outermostGone(_ url: URL) -> URL? {
    let rootKey = Self.key(root)
    let chain = [url] + Self.ancestors(of: url, under: root).filter { Self.key($0) != rootKey }
    return chain.reversed().first(where: isGone)
  }

  // MARK: Internal

  /// One spelling per location, so `/notes/a/` and `/notes/a` are the same folder.
  static func key(_ url: URL) -> String {
    url.standardizedFileURL.path
  }

  // MARK: Private

  private var contentsByPath: [String: FolderContents]

  private static func read(_ folder: URL, under root: URL, with reader: FolderReader) -> FolderContents {
    if [folder, reader.resolvedURL(of: folder)].contains(where: GitFiles.contains) {
      return .closed
    }

    if let ancestor = loopAncestor(of: folder, under: root, with: reader) {
      return .loop(ancestorName: ancestor.lastPathComponent)
    }

    do {
      return .items(FolderListing.items(from: try reader.entries(in: folder)))
    } catch {
      return .unreadable(reason: error.reason)
    }
  }

  /// The folder above `folder`, up to the root, that it resolves to, if any (research R10).
  private static func loopAncestor(of folder: URL, under root: URL, with reader: FolderReader) -> URL? {
    let resolved = key(reader.resolvedURL(of: folder))
    return ancestors(of: folder, under: root).first { key(reader.resolvedURL(of: $0)) == resolved }
  }

  /// `folder`'s parent, its parent, and so on up to and including the root; none for the root.
  private static func ancestors(of folder: URL, under root: URL) -> [URL] {
    let rootKey = key(root)
    guard key(folder) != rootKey else {
      return []
    }

    let chain = sequence(first: folder.deletingLastPathComponent()) { url in
      let urlKey = key(url)
      return urlKey == rootKey || urlKey == "/" ? nil : url.deletingLastPathComponent()
    }

    return Array(chain)
  }

}
