import Foundation

/// Decides what a selected folder shows: its README, else its index, a note before an HTML page, else a
/// placeholder (FR-016; spec 011, FR-014).
public enum FolderLanding: Equatable, Sendable {
  /// Show this file, which is a note or an HTML page.
  case file(URL, kind: FileKind)

  /// No README or index: name the folder and say what it holds.
  case placeholder(name: String, folderCount: Int, fileCount: Int)

  // MARK: Lifecycle

  /// `items` is the folder's listing as the sidebar shows it.
  public init(items: [FolderItem], folderName: String) {
    if let landing = Self.landingPage(in: items) {
      self = landing
    } else {
      let folderCount = items.count(where: \.isFolder)
      self = .placeholder(name: folderName, folderCount: folderCount, fileCount: items.count - folderCount)
    }
  }

  // MARK: Private

  /// Notes' base names checked in order; any Markdown extension, any case.
  private static let noteNames = ["readme", "index"]

  /// HTML pages' whole names, as web servers have them, checked after the notes; any case.
  private static let webPageNames = ["index.html", "index.htm"]

  private static func landingPage(in items: [FolderItem]) -> FolderLanding? {
    let notes = items.filter { $0.kind == .file(.markdown) }
    for name in noteNames {
      if let note = notes.first(where: { ($0.name as NSString).deletingPathExtension.lowercased() == name }) {
        return .file(note.url, kind: .markdown)
      }
    }

    let webPages = items.filter { $0.kind == .file(.webPage) }
    for name in webPageNames {
      if let page = webPages.first(where: { $0.name.lowercased() == name }) {
        return .file(page.url, kind: .webPage)
      }
    }

    return nil
  }
}
