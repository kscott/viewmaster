import Foundation

/// A file as a page: which document it is, what it's made of, and what the window can do with it.
public struct RenderedPage: Equatable, Sendable {

  // MARK: Lifecycle

  public init(id: PageID, contents: PageContents, file: URL) {
    self.id = id
    self.contents = contents
    self.file = file
  }

  // MARK: Public

  /// Which document this is. It comes with the page, never from what's selected by the time the page
  /// is ready.
  public let id: PageID

  public let contents: PageContents

  /// The file it was made from: for a folder's page, its README. The page's relative links,
  /// images and `#id` links resolve in the folder that holds it.
  public let file: URL

  /// Whether View > Show Source has something to switch to: the source behind the page, or back.
  public internal(set) var hasSource = false

  /// What ⌘+ changes: the text, how large the picture is drawn, or the whole page.
  public internal(set) var sizing = PageSizing.text

  /// Whether it's an HTML file, shown at its own address.
  public var isFile: Bool {
    switch contents {
    case .built: false
    case .file: true
    }
  }

  /// What it takes to go to this page from the one showing.
  public func change(from shown: RenderedPage?) -> PageContents.Change {
    guard let shown, shown.id == id else {
      return .load
    }

    return contents.change(from: shown.contents)
  }

}
