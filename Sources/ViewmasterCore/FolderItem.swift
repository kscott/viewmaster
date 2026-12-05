import Foundation

/// One item as the sidebar shows it: a folder, or a file of a known kind.
public struct FolderItem: Equatable, Hashable, Sendable {

  // MARK: Lifecycle

  public init(entry: FolderEntry) {
    url = entry.url
    name = entry.name
    resolvedURL = entry.resolvedURL
    isLink = entry.isLink
    kind = entry.isFolder ? .folder : .file(FileKind(fileName: entry.name))
  }

  // MARK: Public

  public enum Kind: Equatable, Hashable, Sendable {
    case folder
    case file(FileKind)
  }

  public let url: URL
  public let name: String
  public let kind: Kind

  /// Used to catch a symlink that loops back to a folder above it.
  public let resolvedURL: URL

  /// A symlink: the sidebar badges its icon, as Finder does.
  public let isLink: Bool

  public var isFolder: Bool {
    kind == .folder
  }

}
