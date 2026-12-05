import AppKit
import Observation

/// The folders under File > Open Recent: AppKit's own recent list, observable so the menu redraws (FR-003).
@MainActor
@Observable
final class RecentFolders {

  // MARK: Internal

  /// Most recent first, as AppKit keeps them.
  private(set) var folders = NSDocumentController.shared.recentDocumentURLs

  func note(_ folder: URL) {
    NSDocumentController.shared.noteNewRecentDocumentURL(folder)
    reload()
  }

  func clear() {
    NSDocumentController.shared.clearRecentDocuments(nil)
    reload()
  }

  // MARK: Private

  private func reload() {
    folders = NSDocumentController.shared.recentDocumentURLs
  }

}
