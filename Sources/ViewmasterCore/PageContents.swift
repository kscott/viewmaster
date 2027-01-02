import Foundation

/// What a page is made of: a document Viewmaster wrote, or an HTML file or a PDF shown as it is (specs 011, 012).
public enum PageContents: Equatable, Sendable {
  /// The whole document (head, theme and body), and the body's contents alone, for updating the page in
  /// place when the same file changes.
  case built(html: String, fragment: String)

  /// The file itself, at its own address. `version` differs once it's saved again; `script` is what
  /// Viewmaster runs beside it (`AddedScript`).
  case file(version: String, script: String)

  /// A PDF's bytes, read once, so that saving the file can't change them under the viewer, and the password that
  /// opened it, if it took one. `version` differs once it's saved again.
  case pdf(version: String, data: Data, password: String?)

  // MARK: Public

  /// What it takes to go from the page showing to the next.
  public enum Change: Equatable, Sendable {
    case none
    case update(fragment: String)
    case load
  }

  // MARK: Internal

  /// The change from what the same document was made of before. Only a page Viewmaster wrote can change in
  /// place: an HTML file's scripts have made it something else than what's in the file.
  func change(from shown: PageContents) -> Change {
    if case .built(_, let old) = shown, case .built(_, let new) = self {
      if old == new {
        .none
      } else {
        .update(fragment: new)
      }
    } else {
      if shown == self {
        .none
      } else {
        .load
      }
    }
  }
}
