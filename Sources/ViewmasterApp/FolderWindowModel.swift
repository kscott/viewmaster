import Foundation
import Observation
import ViewmasterCore

/// One window's state: which folder, what's read and selected, and what the pane shows. Asks Core; decides nothing.
@MainActor
@Observable
final class FolderWindowModel {

  // MARK: Lifecycle

  /// `state` is what the window remembered at the last quit, or a fresh one.
  init(folder: URL?, state: WindowState = WindowState(), theme: Result<ThemeFiles, PaneProblem>) {
    self.folder = folder
    self.state = state
    highlightedPath = state.selection?.path
    self.theme = theme
    tree = folder.map(FolderTree.init(root:))
    watch()
    refresh()
  }

  // MARK: Internal

  /// Told whenever the folder or what the window remembers changes, so the open windows can be stored.
  @ObservationIgnored var didChange: (() -> Void)?

  private(set) var rows = [OutlineRow]()
  private(set) var content = PaneContent.noFolderOpen

  /// The sidebar row the List highlights: always the selection, once each event is done.
  private(set) var highlightedPath: String?

  private(set) var folder: URL? {
    didSet { didChange?() }
  }

  private(set) var state: WindowState {
    didSet {
      if state.selection != oldValue.selection {
        highlightedPath = state.selection?.path
      }

      if state != oldValue {
        didChange?()
      }
    }
  }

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
    stale = []
    isPaneStale = false
    watch()
    refresh()
  }

  func didClick(_ row: OutlineRow, holdingCommand: Bool) {
    apply(Outline.clicked(row, state: state, holdingCommand: holdingCommand))
  }

  /// The List changed its own highlight, as it does on ⌘-click. It's taken, so the List's record
  /// matches what it draws, then put back to the selection once the event is done. The List can
  /// toggle after the row's click is handled: ignoring its write (a constant binding) left the
  /// highlight the reverse of the selection (#21).
  func listDidHighlight(_ path: String?) {
    highlightedPath = path

    Task { @MainActor [weak self] in
      self?.highlightedPath = self?.state.selection?.path
    }
  }

  func didPress(_ key: OutlineKey) {
    apply(Outline.key(key, state: state, rows: rows))
  }

  func didSetSidebarVisible(_ isVisible: Bool) {
    state.isSidebarVisible = isVisible
  }

  /// The sidebar's width as drawn; only while it's shown, so hiding it doesn't record a collapse.
  func didResizeSidebar(to width: Double) {
    if state.isSidebarVisible {
      state.sidebarWidth = width
    }
  }

  // MARK: Private

  private let theme: Result<ThemeFiles, PaneProblem>
  private let reader = FolderReader()
  private var tree: FolderTree?

  /// The background read under way, if any; one at a time.
  private var loading: Task<Void, Never>?

  /// Watches the opened folder while the window is open; released with the window.
  private var watcher: FolderWatcher?

  /// The opened folder as the watcher spells changed paths.
  private var watchedRoot: URL?

  /// Folders changed on disk, waiting for the next background read.
  private var stale = [URL]()

  /// The pane's item changed on disk; it's shown again once the changed folders are read.
  private var isPaneStale = false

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

    guard loading == nil else {
      return
    }

    let pending = stale + Outline.foldersToLoad(state: state, tree: tree)
    guard !pending.isEmpty else {
      showSelectionIfStale()
      return
    }

    stale = []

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

  /// Starts watching the opened folder; the old watcher, if any, stops as it's released.
  private func watch() {
    watchedRoot = folder.map(reader.canonicalURL(of:))

    watcher = watchedRoot.flatMap { root in
      FolderWatcher(folder: root) { [weak self] paths in
        self?.didChangeOnDisk(paths)
      }
    }
  }

  private func didChangeOnDisk(_ paths: [String]) {
    guard let tree, let watchedRoot else {
      return
    }

    let changes = DiskChanges(paths: paths, watchedRoot: watchedRoot, tree: tree, selection: state.selection)
    stale += changes.foldersToReread
    isPaneStale = isPaneStale || changes.isPaneAffected
    loadOutline()
  }

  private func showSelectionIfStale() {
    guard isPaneStale else {
      return
    }

    isPaneStale = false
    showSelection()
  }

  /// A selection whose folders aren't read yet is shown again once the reads land.
  private func showSelection() {
    content = SelectionPreview.content(for: state.selection, in: tree, reader: reader, theme: theme)
    isPaneStale = content == .notReadYet
  }

}
