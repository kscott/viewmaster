import Foundation

/// A file's text as the page shows it: highlighted by the page's script, straight on the page
/// (spec 007, FR-002; contracts/page-script.md).
enum SourceFragment {

  // MARK: Internal

  /// `language` nil is plain text, which wraps.
  static func html(from text: String, language: SourceLanguage?, limits: RenderLimits) -> String {
    let isWrapped = language?.wrapsLines ?? true
    let classes = isWrapped ? "viewmaster-source viewmaster-wraps" : "viewmaster-source"
    let coloring = language.map { attributes(for: $0, limits: limits) } ?? ""
    return "<pre class=\"\(classes)\"\(coloring)><code>\(HTMLText.escaped(text))</code></pre>"
  }

  // MARK: Private

  private static func attributes(for language: SourceLanguage, limits: RenderLimits) -> String {
    [
      ("lang", language.name),
      ("data-color-now", "\(limits.charactersColoredAtOnce)"),
      ("data-color-time", "\(limits.secondsToColor)"),
      ("data-piece-time", String(format: "%.7f", limits.secondsPerPiece)),
      ("data-no-colors", PageNote.noColors.rawValue),
    ]
    .map { " \($0)=\"\(HTMLText.escaped($1))\"" }
    .joined()
  }

}
