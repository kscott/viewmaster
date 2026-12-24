/// The search text and options as the regular expression the page looks for, in JavaScript's
/// syntax (FR-011).
public struct FindPattern: Encodable, Equatable, Sendable {

  // MARK: Lifecycle

  /// Nil when there's no text to look for.
  public init?(text: String, options: FindOptions) {
    guard !text.isEmpty else {
      return nil
    }

    let start =
      switch options.match {
      case .contains: ""
      case .startsWith,
           .fullWord: "(?<!\(Self.wordCharacter))"
      }

    let end =
      switch options.match {
      case .contains,
           .startsWith: ""
      case .fullWord: "(?!\(Self.wordCharacter))"
      }

    source = start + Self.escaped(text) + end
    flags = options.ignoresCase ? "giu" : "gu"
  }

  // MARK: Public

  public let source: String
  public let flags: String

  // MARK: Private

  /// A letter, an accent added to one, a digit or an underscore, in any script.
  private static let wordCharacter = #"[\p{L}\p{M}\p{N}_]"#

  /// The characters JavaScript lets a pattern escape. Its Unicode mode refuses to escape any
  /// other, which rules out Foundation's own escaping.
  private static let syntaxCharacters = Set(#"^$\.*+?()[]{}|/"#.unicodeScalars)

  /// The quotation marks the Mac's own web search takes for one another, measured on macOS 27.3
  /// (Ken, 2026-12-23: "match the standard").
  private static let singleQuotes = "'‘’‚‛‹›׳"
  private static let doubleQuotes = "\"“”„‟«»״"

  /// Any run of spaces and line breaks.
  private static let whitespace = #"\s+"#

  /// The text as it may read on the page: a space there may be a line break in the file, and a
  /// straight quote is shown curly.
  ///
  /// Goes by Unicode scalar, as JavaScript does: a bracket with an accent after it is one
  /// character to Swift, and would slip through.
  private static func escaped(_ text: String) -> String {
    text.unicodeScalars.reduce(into: [String]()) { pieces, scalar in
      let piece = scalar.properties.isWhitespace ? whitespace : escaped(scalar)
      if piece != whitespace || pieces.last != whitespace {
        pieces.append(piece)
      }
    }
    .joined()
  }

  private static func escaped(_ scalar: Unicode.Scalar) -> String {
    switch scalar {
    case _ where singleQuotes.unicodeScalars.contains(scalar): "[\(singleQuotes)]"
    case _ where doubleQuotes.unicodeScalars.contains(scalar): "[\(doubleQuotes)]"
    case _ where syntaxCharacters.contains(scalar): "\\\(scalar)"
    default: String(scalar)
    }
  }

}
