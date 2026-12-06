import Foundation

/// The approved "what's new" for one release: the Markdown for the GitHub Release, and its HTML
/// for the update dialog, rendered by Apex like every page.
public struct ReleaseNotes: Equatable, Sendable {

  // MARK: Lifecycle

  /// `folder` is where the notes file lives, so anything they link resolves beside it.
  public init(markdown: String, version: AppVersion, folder: URL) throws(ReleaseProblem) {
    guard !markdown.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
      throw .notesEmpty(version)
    }

    self.markdown = markdown
    self.version = version
    html = MarkdownRenderer.html(from: MarkdownSource(text: markdown, folder: folder), settings: .releaseNotes)
  }

  // MARK: Public

  public let markdown: String
  public let version: AppVersion
  public let html: String

}
