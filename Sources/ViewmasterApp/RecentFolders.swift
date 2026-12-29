import AppKit
import Observation

// MARK: - RecentDocuments

/// AppKit's recent list, or a test's own in its place.
@MainActor
protocol RecentDocuments {
  var recentDocumentURLs: [URL] { get }

  func noteNewRecentDocumentURL(_ url: URL)
  func clearRecentDocuments(_ sender: Any?)
}

// MARK: - NSDocumentController + RecentDocuments

extension NSDocumentController: RecentDocuments { }

// MARK: - RecentFolders

/// The folders under File > Open Recent: AppKit's own recent list, observable so the menu redraws (FR-003).
@MainActor
@Observable
final class RecentFolders {

  // MARK: Lifecycle

  init(documents: any RecentDocuments = NSDocumentController.shared) {
    self.documents = documents
    folders = documents.recentDocumentURLs
  }

  // MARK: Internal

  /// Most recent first, as AppKit keeps them.
  private(set) var folders: [URL]

  func note(_ folder: URL) {
    documents.noteNewRecentDocumentURL(folder)
    reload()
  }

  func clear() {
    documents.clearRecentDocuments(nil)
    reload()
  }

  // MARK: Private

  private let documents: any RecentDocuments

  private func reload() {
    folders = documents.recentDocumentURLs
  }

}
