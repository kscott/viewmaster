import Foundation

/// What a page is made of: a document Viewmaster wrote, or an HTML file shown as it is (spec 011).
public enum PageContents: Equatable, Sendable {
  /// The whole document (head, theme and body), and the body's contents alone, for updating the page in
  /// place when the same file changes.
  case built(html: String, fragment: String)

  /// The file itself, at its own address. `version` differs once it's saved again; `script` is what
  /// Viewmaster runs beside it (`AddedScript`).
  case file(version: String, script: String)

  // MARK: Public

  /// What it takes to go from the page showing to the next.
  public enum Change: Equatable, Sendable {
    case none
    case update(fragment: String)
    case load
  }

  // MARK: Internal

  /// The change from what the same document was made of before. An HTML file is always loaded again:
  /// its scripts have made it something else than what's in the file.
  func change(from shown: PageContents) -> Change {
    switch (shown, self) {
    case (.built(_, let old), .built(_, let new)):
      old == new ? .none : .update(fragment: new)
    case (.file, .file):
      shown == self ? .none : .load
    case (.built, .file),
         (.file, .built):
      .load
    }
  }
}
