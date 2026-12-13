import Foundation

/// The window's title: the path from the opened folder to what's showing (FR-007).
///
/// Worked out from the paths alone, never the disk, so a selection that's gone still titles as
/// where it was.
public enum WindowTitle {

  // MARK: Public

  /// The root's name, the folders down to `selection`, and its name with its extension, joined
  /// with ` › `. The root's name for nil or the root itself; a selection outside the root
  /// titles as its own name alone.
  public static func text(root: URL, selection: URL?) -> String {
    let root = root.standardizedFileURL
    guard let selection = selection?.standardizedFileURL else {
      return root.lastPathComponent
    }

    let rootParts = root.pathComponents
    let parts = selection.pathComponents
    guard parts.starts(with: rootParts) else {
      return selection.lastPathComponent
    }

    return ([root.lastPathComponent] + parts.dropFirst(rootParts.count)).joined(separator: separator)
  }

  // MARK: Private

  private static let separator = " › "

}
