import Foundation

/// Decides what a selected folder shows: its README, else its index, else a placeholder (FR-016).
public enum FolderLanding: Equatable, Sendable {
  /// Render this Markdown file.
  case file(URL)

  /// No README or index: name the folder and say what it holds.
  case placeholder(name: String, folderCount: Int, fileCount: Int)

  // MARK: Lifecycle

  /// `items` is the folder's listing as the sidebar shows it.
  public init(items: [FolderItem], folderName: String) {
    if let page = Self.landingPage(in: items) {
      self = .file(page.url)
    } else {
      let folderCount = items.count(where: \.isFolder)
      self = .placeholder(name: folderName, folderCount: folderCount, fileCount: items.count - folderCount)
    }
  }

  // MARK: Private

  /// Base names checked in order; any Markdown extension, any case.
  private static let landingNames = ["readme", "index"]

  private static func landingPage(in items: [FolderItem]) -> FolderItem? {
    let markdown = items.filter { $0.kind == .file(.markdown) }
    for name in landingNames {
      if let page = markdown.first(where: { baseName(of: $0) == name }) {
        return page
      }
    }

    return nil
  }

  private static func baseName(of item: FolderItem) -> String {
    (item.name as NSString).deletingPathExtension.lowercased()
  }
}
