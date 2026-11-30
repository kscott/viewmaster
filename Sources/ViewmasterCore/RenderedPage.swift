import Foundation

/// A Markdown file as a complete themed page, plus its body for updating the page in place.
public struct RenderedPage: Equatable, Sendable {

  // MARK: Lifecycle

  public init(html: String, fragment: String) {
    self.html = html
    self.fragment = fragment
  }

  // MARK: Public

  /// The whole document: head, theme and body.
  public let html: String

  /// Apex's output alone, for `viewmaster.update` when the same file changes.
  public let fragment: String

}
