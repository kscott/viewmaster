import Foundation

// MARK: - TextMatch

/// Where a search found its text: a page, counted from 0, and the characters in that page's text.
public struct TextMatch: Equatable, Sendable {

  // MARK: Lifecycle

  public init(page: Int, range: NSRange) {
    self.page = page
    self.range = range
  }

  // MARK: Public

  public let page: Int
  public let range: NSRange

}

// MARK: - Finding in a PDF's text

extension FindPattern {
  /// Every match in the text of a PDF's pages, in reading order, by the rules a note is searched by. A match can
  /// run over the end of a line, but not of a page (spec 012, FR-005).
  public func matches(inPages pages: [String]) throws -> [TextMatch] {
    let expression = try NSRegularExpression(
      pattern: source,
      options: flags.contains("i") ? .caseInsensitive : [],
    )

    return pages.enumerated().flatMap { page, text in
      expression
        .matches(in: text, range: NSRange(location: 0, length: text.utf16.count))
        .map { TextMatch(page: page, range: $0.range) }
    }
  }
}
