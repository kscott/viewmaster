import Foundation

/// Titles a folder window with the name of what it shows; the path to it is in the status bar
/// (spec 006, FR-015).
public enum WindowTitle {
  public static func text(root: URL, selection: URL?) -> String {
    (selection ?? root).lastPathComponent
  }
}
