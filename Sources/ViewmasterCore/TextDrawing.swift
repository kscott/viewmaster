/// What a text file's page shows, and whether that's its text interpreted, with a source behind it (#156).
struct TextDrawing {

  // MARK: Lifecycle

  /// The file's text as it is, colored by `language`.
  init(source text: String, _ language: SourceLanguage?, limits: RenderLimits, hasSource: Bool = false) {
    fragment = SourceFragment.html(from: text, language: language, limits: limits)
    self.hasSource = hasSource
  }

  /// Something made from the file's text.
  init(interpreted fragment: String, sizing: PageSizing = .text) {
    self.fragment = fragment
    self.sizing = sizing
    hasSource = true
  }

  // MARK: Internal

  var fragment: String
  let hasSource: Bool
  var sizing = PageSizing.text

  /// The same, with a line above it that says why it's shown this way.
  func noting(_ note: PageNote) -> TextDrawing {
    var noted = self
    noted.fragment = note.html + fragment
    return noted
  }

}
