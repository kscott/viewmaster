import Foundation

/// A file as a complete themed page, plus its body for updating the page in place.
public struct RenderedPage: Equatable, Sendable {

  // MARK: Lifecycle

  public init(id: PageID, html: String, fragment: String, file: URL) {
    self.id = id
    self.html = html
    self.fragment = fragment
    self.file = file
  }

  // MARK: Public

  /// Which document this is. It comes with the page, never from what's selected by the time the page
  /// is ready.
  public let id: PageID

  /// The whole document: head, theme and body.
  public let html: String

  /// The body's contents alone, for `viewmaster.update` when the same file changes.
  public let fragment: String

  /// The file it was made from: for a folder's page, its README. The page's relative links,
  /// images and `#id` links resolve in the folder that holds it.
  public let file: URL

  /// Whether View > Show Source has something to switch to: the source behind the page, or back.
  public internal(set) var hasSource = false

  /// What ⌘+ changes: the text, or how large the picture is drawn.
  public internal(set) var sizing = PageSizing.text

}
