import Foundation

/// What a window's status bar says: where the link he points at goes, or that one leads nowhere (spec
/// 006, FR-007, FR-013).
public struct StatusLine: Equatable, Sendable {

  // MARK: Lifecycle

  /// A message comes before a link; nil with neither. `page` is the file the page is shown from, which
  /// a `#id` link is in.
  public init?(root: URL, page: URL?, pointingAt link: URL?, message: String?, home: URL) {
    if let message {
      text = message
    } else if let link {
      text = Self.text(for: link, page: page, root: root, home: home)
    } else {
      return nil
    }
  }

  // MARK: Public

  public let text: String

  /// A link leads to nothing.
  public static func missing(_ file: URL, root: URL, home: URL) -> String {
    "Can’t find “\(path(of: file, root: root, home: home))”"
  }

  /// Nothing on this Mac opens what a link leads to.
  public static func noApp(for link: URL) -> String {
    "No app opens “\(link.isFileURL ? link.lastPathComponent : link.absoluteString)”"
  }

  // MARK: Private

  /// A link's address, or for a file the path to it and the heading it names.
  private static func text(for link: URL, page: URL?, root: URL, home: URL) -> String {
    guard let file = LinkTarget.file(at: link) else {
      return link.absoluteString
    }

    let named = LinkTarget.heading(in: file)
    let heading = named.map { "#\($0)" } ?? ""

    // In a note `#id` comes as a link to its folder, in an HTML file as one to the file itself.
    if
      file.fragment != nil,
      let page,
      [page, page.deletingLastPathComponent()].map(FolderTree.key).contains(FolderTree.key(file))
    {
      if FileKind(fileName: page.lastPathComponent) == .pdf, let place = named.flatMap(PDFPlace.init) {
        return "Page \(place.page + 1)"
      }

      return page.lastPathComponent + heading
    }

    return path(of: file, root: root, home: home) + heading
  }

  /// Below the opened folder, the path from it; elsewhere at home, from `~`. Paths are compared as
  /// written: standardizing one drops its `/private` only when the file is there, and this one may not be.
  private static func path(of file: URL, root: URL, home: URL) -> String {
    let path = file.path
    let rootPath = root.path
    let homePath = home.path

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
