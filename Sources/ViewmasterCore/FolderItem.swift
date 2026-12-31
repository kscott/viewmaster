import Foundation

/// One item as the sidebar shows it: a folder, or a file of a known kind.
public struct FolderItem: Equatable, Hashable, Sendable {

  // MARK: Lifecycle

  public init(entry: FolderEntry) {
    url = entry.url
    name = entry.name
    resolvedURL = entry.resolvedURL
    isLink = entry.isLink
    isGitFile = GitFiles.contains(entry.url) || GitFiles.contains(entry.resolvedURL)

    // A symlink's kind is its target's, whatever the link is called.
    kind = entry.isFolder ? .folder : .file(FileKind(fileName: entry.resolvedURL.lastPathComponent))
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

  /// Git's own, or a link that leads there: listed, but never opened.
  public let isGitFile: Bool

  public var isFolder: Bool {
    kind == .folder
  }

  /// By its name alone, as the product spec has it; Finder also hides items marked hidden.
  public var isHidden: Bool {
    name.hasPrefix(".")
  }

}
