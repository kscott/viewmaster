import Foundation

/// A bundled theme: the file names of its stylesheet and its light and dark code colors.
public struct Theme: Equatable, Sendable {

  // MARK: Public

  /// Marked's GitHub theme with Highlight.js's GitHub colors (Resources/Theme/SOURCES.md).
  public static let github = Theme(
    name: "GitHub",
    stylesheet: "github.css",
    lightSyntax: "syntax-github.css",
    darkSyntax: "syntax-github-dark.css",
  )

  public let name: String
  public let stylesheet: String
  public let lightSyntax: String
  public let darkSyntax: String

}
