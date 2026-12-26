import Foundation

/// One name in the path bar: a folder on the way to what's showing, or what the path ends at
/// (spec 006, FR-012).
public struct PathPart: Equatable, Sendable {

  public let name: String
  public let url: URL
  public let kind: FolderItem.Kind

  /// The path from the opened folder to `item`, or the folder alone with nothing selected.
  public static func parts(root: URL, item: FolderItem?) -> [PathPart] {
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

}
