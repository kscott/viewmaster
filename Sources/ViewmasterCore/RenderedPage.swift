import Foundation

/// A Markdown file as a complete themed page, plus its body for updating the page in place.
public struct RenderedPage: Equatable, Sendable {

  // MARK: Lifecycle

  public init(html: String, fragment: String, folder: URL) {
    self.html = html
    self.fragment = fragment
    self.folder = folder
  }

  // MARK: Public

  /// The whole document: head, theme and body.
  public let html: String

  /// Apex's output alone, for `viewmaster.update` when the same file changes.
  public let fragment: String

  /// The page's base: where its relative links, images and `#id` links resolve.
  public let folder: URL

}
