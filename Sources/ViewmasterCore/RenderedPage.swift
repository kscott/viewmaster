import Foundation

/// A Markdown file as a complete themed page, plus its body for updating the page in place.
public struct RenderedPage: Equatable, Sendable {

  // MARK: Lifecycle

  public init(html: String, fragment: String, file: URL) {
    self.html = html
    self.fragment = fragment
    self.file = file
  }

  // MARK: Public

  /// The whole document: head, theme and body.
  public let html: String

  /// Apex's output alone, for `viewmaster.update` when the same file changes.
  public let fragment: String

  /// The Markdown file it was made from: for a folder's page, its README. The page's relative links,
  /// images and `#id` links resolve in the folder that holds it.
  public let file: URL

}
