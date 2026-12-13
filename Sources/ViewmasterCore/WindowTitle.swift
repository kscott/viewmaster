import Foundation

/// The window's title: the path from the opened folder to what's showing (FR-007).
///
/// Worked out from the paths alone, never the disk, so a selection that's gone still titles as
/// where it was.
public enum WindowTitle {

  // MARK: Public

  /// The root's name, the folders down to `selection`, and its name with its extension, joined
  /// with ` › `; the root's name for nil or the root itself. `selection` is inside `root`, as
  /// everything a window shows is.
  public static func text(root: URL, selection: URL?) -> String {
    let root = root.standardizedFileURL
    guard let selection = selection?.standardizedFileURL else {
      return root.lastPathComponent
    }

    let below = selection.pathComponents.dropFirst(root.pathComponents.count)
    return ([root.lastPathComponent] + below).joined(separator: separator)
  }

  // MARK: Private

  private static let separator = " › "

}
