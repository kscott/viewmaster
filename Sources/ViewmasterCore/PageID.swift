import Foundation

/// Which document a page is: the item it shows, and whether as its page or its source. Two pages with
/// the same ID are one document, and the newer updates it in place.
public struct PageID: Equatable, Hashable, Sendable {

  // MARK: Lifecycle

  /// `item` is what's selected, or the opened folder.
  public init(item: URL, form: Form) {
    path = item.path
    self.form = form
  }

  // MARK: Public

  public enum Form: Equatable, Hashable, Sendable {
    /// What the file makes: a rendered note, a picture, or a code file's text.
    case page

    /// The text behind it, by View > Show Source.
    case source
  }

  public let path: String
  public let form: Form

}
