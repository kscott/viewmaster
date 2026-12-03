import Foundation
import Observation
import ViewmasterCore

/// One window's state: which folder, what's read and selected, and what the pane shows. Asks Core; decides nothing.
@MainActor
@Observable
final class FolderWindowModel {

  // MARK: Lifecycle

  init(folder: URL?, theme: Result<ThemeFiles, PaneProblem>) {
    self.folder = folder
    self.theme = theme
    tree = folder.map(FolderTree.init(root:))
    refresh()
  }

  // MARK: Internal

  private(set) var folder: URL?
  private(set) var state = WindowState()
  private(set) var rows = [OutlineRow]()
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
    tree = FolderTree(root: folder)
    state = WindowState()
    refresh()
  }

  func didClick(_ item: FolderItem) {
    apply(Outline.clicked(item, state: state))
  }

  func didPress(_ key: OutlineKey) {
    apply(Outline.key(key, state: state, rows: rows))
  }

  func didSetSidebarVisible(_ isVisible: Bool) {
    state.isSidebarVisible = isVisible
  }

  // MARK: Private

  private let theme: Result<ThemeFiles, PaneProblem>
  private let reader = FolderReader()
  private var tree: FolderTree?

  private func apply(_ next: WindowState) {
    let isNewSelection = next.selection != state.selection
    state = next
    loadOutline()

    if isNewSelection {
      showSelection()
    }
  }

  private func refresh() {
    loadOutline()
    showSelection()
  }

  /// Reads whatever the outline now needs, until nothing on view is left unread.
  private func loadOutline() {
    guard var tree else {
      rows = []
      return
    }

    var pending = Outline.foldersToLoad(state: state, tree: tree)
    while !pending.isEmpty {
      tree = pending.reduce(tree) { $0.loading($1, with: reader) }
      pending = Outline.foldersToLoad(state: state, tree: tree)
    }

    self.tree = tree
    state = state.reconciled(with: tree)
    rows = Outline.rows(tree: tree, expanded: state.expanded)
  }

  private func showSelection() {
    content = SelectionPreview.content(for: state.selection, in: tree, reader: reader, theme: theme)
  }

}
