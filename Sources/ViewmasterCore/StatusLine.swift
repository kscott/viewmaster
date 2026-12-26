import Foundation

/// What a window's status bar says: the path to what's showing, or in its place where the link he
/// points at goes, or that one leads nowhere (spec 006, FR-007, FR-012, FR-013).
public enum StatusLine: Equatable, Sendable {
  case path([PathPart])
  case link(String)
  case message(String)

  // MARK: Lifecycle

  /// A message comes before a link, and a link before the path. `item` is what's showing, nil for the
  /// opened folder; `page` is the file it's shown from, which a `#id` link is in.
  public init(root: URL, item: FolderItem?, page: URL?, pointingAt link: URL?, message: String?, home: URL) {
    if let message {
      self = .message(message)
    } else if let link {
      self = .link(Self.text(for: link, page: page, root: root, home: home))
    } else {
      self = .path(Self.parts(root: root, item: item))
    }
  }

  // MARK: Public

  /// One folder in the path, or what it ends at.
  public struct PathPart: Equatable, Sendable {
    public let name: String
    public let url: URL
    public let kind: FolderItem.Kind

    /// The system symbol the sidebar draws for it.
    public var symbol: String {
      SidebarSymbol.name(for: FolderItem(entry: FolderEntry(url: url, isFolder: kind == .folder, resolvedURL: url)))
    }
  }

  /// A link leads to nothing.
  public static func missing(_ file: URL, root: URL, home: URL) -> String {
    "Can’t find “\(path(of: file, root: root, home: home))”"
  }

  /// Nothing on this Mac opens what a link leads to.
  public static func noApp(for link: URL) -> String {
    "No app opens “\(link.isFileURL ? link.lastPathComponent : link.absoluteString)”"
  }

  // MARK: Private

  private static func parts(root: URL, item: FolderItem?) -> [PathPart] {
    let top = PathPart(name: root.lastPathComponent, url: root, kind: .folder)
    guard let item else {
      return [top]
    }

    let names = item.url.pathComponents.dropFirst(root.pathComponents.count)
    let folders = names.dropLast().indices.map { index in
      let url = names[...index].reduce(root) { $0.appendingPathComponent($1, isDirectory: true) }
      return PathPart(name: names[index], url: url, kind: .folder)
    }

    return [top] + folders + [PathPart(name: item.name, url: item.url, kind: item.kind)]
  }

  /// A link's address, or for a file the path to it and the heading it names.
  private static func text(for link: URL, page: URL?, root: URL, home: URL) -> String {
    guard let file = LinkTarget.file(at: link) else {
      return link.absoluteString
    }

    let heading = LinkTarget.heading(in: file).map { "#\($0)" } ?? ""

    if file.fragment != nil, let page, FolderTree.key(file) == FolderTree.key(page.deletingLastPathComponent()) {
      return page.lastPathComponent + heading
    }

    return path(of: file, root: root, home: home) + heading
  }

  /// Below the opened folder, the path from it; elsewhere at home, from `~`.
  private static func path(of file: URL, root: URL, home: URL) -> String {
    let path = FolderTree.key(file)
    let rootPath = FolderTree.key(root)
    let homePath = FolderTree.key(home)

    if path == rootPath {
      return root.lastPathComponent
    } else if path.hasPrefix(rootPath + "/") {
      return String(path.dropFirst(rootPath.count + 1))
    } else if path.hasPrefix(homePath + "/") {
      return "~" + path.dropFirst(homePath.count)
    } else {
      return path
    }
  }
}
