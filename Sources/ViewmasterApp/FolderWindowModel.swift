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

  func didClick(_ row: OutlineRow) {
    apply(Outline.clicked(row, state: state))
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

  /// The background read under way, if any; one at a time.
  private var loading: Task<Void, Never>?

  /// Reads `folders` into `tree` off the main thread.
  @concurrent
  private nonisolated static func reading(
    _ folders: [URL],
    into tree: FolderTree,
    with reader: FolderReader,
  ) async -> FolderTree {
    folders.reduce(tree) { $0.loading($1, with: reader) }
  }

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

  /// Draws what's read so far, then reads what the outline needs next in the background.
  private func loadOutline() {
    guard let tree else {
      rows = []
      return
    }

    state = state.reconciled(with: tree)
    rows = Outline.rows(tree: tree, expanded: state.expanded)

    let pending = Outline.foldersToLoad(state: state, tree: tree)
    guard loading == nil, !pending.isEmpty else {
      return
    }

    loading = Task { [reader] in
      didRead(await Self.reading(pending, into: tree, with: reader))
    }
  }

  /// Keeps the result unless another folder was opened meanwhile, then reads on until nothing is left.
  private func didRead(_ read: FolderTree) {
    loading = nil

    if read.root == tree?.root {
      tree = read
    }

    loadOutline()
  }

  private func showSelection() {
    content = SelectionPreview.content(for: state.selection, in: tree, reader: reader, theme: theme)
  }

}
