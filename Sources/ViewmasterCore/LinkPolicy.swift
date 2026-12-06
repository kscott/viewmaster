import Foundation

/// Decides what clicking a link in a note does (FR-022, spec clarification 1, research R7).
public enum LinkPolicy: Equatable, Sendable {
  /// A footnote or heading link in this page: scroll to the element with this ID.
  case scroll(toID: String)

  /// A web or mail link: hand it to the default app.
  case openExternally

  /// Anything else, such as a link to another note: nothing happens yet.
  case ignore

  // MARK: Lifecycle

  /// `folder` is the page's base: the note's folder, which a bare `#id` link resolves against.
  public init(link: URL, folder: URL) {
    // A link in the page arrives at its address (`PageAddress`); decide on the file it names.
    let link = PageAddress.file(at: link) ?? link

    if let scheme = link.scheme?.lowercased(), Self.externalSchemes.contains(scheme) {
      self = .openExternally
    } else if let id = link.fragment, !id.isEmpty, Self.isSameFolder(link, folder) {
      self = .scroll(toID: id.removingPercentEncoding ?? id)
    } else {
      self = .ignore
    }
  }

  // MARK: Private

  private static let externalSchemes: Set = ["http", "https", "mailto"]

  private static func isSameFolder(_ link: URL, _ folder: URL) -> Bool {
    link.isFileURL && link.standardizedFileURL.path == folder.standardizedFileURL.path
  }
}
