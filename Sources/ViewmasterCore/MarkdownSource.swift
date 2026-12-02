import Foundation

/// A Markdown file's text and the folder it lives in, so includes and images resolve beside it.
public struct MarkdownSource: Equatable, Sendable {

  // MARK: Lifecycle

  public init(text: String, folder: URL) {
    self.text = text
    self.folder = folder
  }

  /// The text of `file`, placed in the folder that holds it.
  public init(text: String, file: URL) {
    self.init(text: text, folder: file.deletingLastPathComponent())
  }

  // MARK: Public

  public let text: String
  public let folder: URL

}
