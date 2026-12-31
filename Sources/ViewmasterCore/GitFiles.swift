import Foundation

/// Says whether a path is git's own, `.git` or anything inside it, which Viewmaster never lists or
/// shows (spec 010, FR-008).
public enum GitFiles {
  /// What the window says when something leads there.
  public static let explanation = "Viewmaster doesn’t show what’s inside “.git”"

  /// Judged by the path as written, in any case, as the Mac's file system finds it.
  public static func contains(_ url: URL) -> Bool {
    url.pathComponents.contains { $0.lowercased() == ".git" }
  }
}
