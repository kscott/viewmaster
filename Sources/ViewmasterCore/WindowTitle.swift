import Foundation

/// The window's title: the path from the opened folder to what's showing (FR-007), worked out
/// from the paths alone.
public enum WindowTitle {

  // MARK: Public

  /// The root's name, the folders down to `selection`, and its name with its extension, joined
  /// with ` › `; the root's name for nil. `selection` is a sidebar row's URL, inside `root`, as
  /// everything a window shows is.
  public static func text(root: URL, selection: URL?) -> String {
    guard let selection else {
      return root.lastPathComponent
    }

    let below = selection.pathComponents.dropFirst(root.pathComponents.count)
    return ([root.lastPathComponent] + below).joined(separator: separator)
  }

  // MARK: Private

  private static let separator = " › "

}
