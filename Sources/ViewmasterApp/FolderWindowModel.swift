import Foundation
import Observation
import ViewmasterCore

/// One window's state: which folder, what's selected, and what the pane shows. Asks Core; decides nothing.
@MainActor
@Observable
final class FolderWindowModel {

  // MARK: Lifecycle

  init(folder: URL?, theme: Result<ThemeFiles, PaneProblem>) {
    self.folder = folder
    self.theme = theme
    refresh()
  }

  // MARK: Internal

  private(set) var folder: URL?
  private(set) var state = WindowState()
  private(set) var content = PaneContent.noFolderOpen

  /// Which document the pane shows, so the page can tell a new file from an edit to the same one.
  var documentID: String {
    state.selection?.path ?? folder?.path ?? ""
  }

  var title: String {
    folder?.lastPathComponent ?? "Viewmaster"
  }

  /// Opens `folder` in this window, starting from its top (spec clarification 2).
  func open(_ folder: URL) {
    self.folder = folder
    state = WindowState()
    refresh()
  }

  func refresh() {
    content = SelectionPreview.content(for: nil, in: folder, reader: reader, theme: theme)
  }

  // MARK: Private

  private let theme: Result<ThemeFiles, PaneProblem>
  private let reader = FolderReader()

}
