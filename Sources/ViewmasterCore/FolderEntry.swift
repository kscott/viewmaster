import Foundation

/// One item in a folder as the file system reports it, before any decision about showing it.
public struct FolderEntry: Equatable, Sendable {

  // MARK: Lifecycle

  public init(url: URL, isFolder: Bool, resolvedURL: URL, isLink: Bool = false) {
    self.url = url
    self.isFolder = isFolder
    self.resolvedURL = resolvedURL
    self.isLink = isLink
  }

  // MARK: Public

  /// Where the item sits inside the opened folder; not resolved.
  public let url: URL

  /// Whether it's a folder, after following a symlink.
  public let isFolder: Bool

  /// The item with symlinks followed; the same as `url` for anything that isn't a symlink.
  public let resolvedURL: URL

  /// Whether the item itself is a symlink; a link higher up the path doesn't count.
  public let isLink: Bool

  /// The name on disk.
  public var name: String {
    url.lastPathComponent
  }

}
