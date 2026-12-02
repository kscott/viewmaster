import Foundation

/// One item as the sidebar shows it: a folder, or a file of a known kind.
public struct FolderItem: Equatable, Hashable, Sendable {

  // MARK: Lifecycle

  public init(entry: FolderEntry) {
    url = entry.url
    name = entry.name
    resolvedURL = entry.resolvedURL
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

  public var isFolder: Bool {
    kind == .folder
  }

}
