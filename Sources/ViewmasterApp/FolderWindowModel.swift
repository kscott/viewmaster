import Foundation
import Observation
import ViewmasterCore

// MARK: - FolderWindowModel

/// One window's state: which folder, what's read and selected, and what the pane shows. Asks Core; decides nothing.
@MainActor
@Observable
final class FolderWindowModel {

  // MARK: Lifecycle

  /// `state` is what the window remembered at the last quit, or a fresh one. `start` is where its page
  /// starts, when a link says; otherwise at the place in `state`.
  init(
    folder: URL?,
    state: WindowState = WindowState(),
    start: PageStart? = nil,
    theme: Result<ThemeFiles, PaneProblem>,
    finder: PageFinder,
  ) {
    self.folder = folder
    self.state = state
    self.theme = theme
    self.finder = finder
    tree = folder.map(FolderTree.init(root:))
    navigator.window = self
    navigator.begin(at: state.selection, start: start)
    watch()
    refresh()
  }

  // MARK: Internal

  /// This window's search in the page the pane shows.
  let finder: PageFinder

  /// This window's links, and Back and Forward.
  let navigator = PageNavigator()

  /// Told whenever the folder or what the window remembers changes, so the open windows can be stored.
  @ObservationIgnored var didChange: (() -> Void)?

  private(set) var rows = [OutlineRow]()
  private(set) var content = PaneContent.noFolderOpen

  private(set) var folder: URL? {
    didSet { didChange?() }
  }

  private(set) var state: WindowState {
    didSet {
      if state != oldValue {
        didChange?()
      }
    }
  }

  /// What the window shows: the selection, or the folder with nothing selected.
  var shownItem: URL? {
    state.selection ?? folder
  }

  /// Which document the pane shows, so the page can tell a new file from an edit to the same one.
  var documentID: String {
    shownItem?.path ?? ""
  }

  /// What's selected, as the sidebar lists it; nil for the opened folder, or when it's gone.
  var selectedItem: FolderItem? {
    state.selection.flatMap { tree?.item(at: $0) ?? reader.item(at: $0) }
  }

  /// The file the page showing was made from.
  var pageFile: URL? {
    switch content {
    case .page(let page):
      page.file
    default:
      nil
    }
  }

  /// Where Ken last was in what's showing, which a relaunch goes back to.
  var place: PageStart? {
    state.place?.offset(for: shownItem).map { .place(offset: $0, size: textSize) }
  }

  var title: String {
    guard let folder else {
      return "Viewmaster"
    }

    return WindowTitle.text(root: folder, selection: state.selection)
  }

  /// The file behind the title's proxy icon: what's shown, a link followed to its target.
  var proxyItem: URL? {
    guard let tree, let shownItem else {
      return shownItem
    }

    return tree.resolvedURL(of: shownItem)
  }

  /// Opens another folder in this window, showing what `window` has selected, or the folder's top
  /// (spec clarification 2).
  func open(_ window: OpenFolders.Window) {
    folder = window.folder
    tree = FolderTree(root: window.folder)
    state = window.state
    stale = []
    isPaneStale = false
    navigator.begin(at: state.selection, start: nil)
    watch()
    refresh()
  }

  /// Shows `item`, as a link or the trail asks; nil is the opened folder. The sidebar opens down to it.
  func select(_ item: URL?) {
    var next = state
    next.selection = item.map { tree?.item(at: $0)?.url ?? $0 }
    apply(next)
  }

  func didClick(_ row: OutlineRow, holdingCommand: Bool) {
    didChoose(Outline.clicked(row, state: state, holdingCommand: holdingCommand), by: .click)
  }

  /// A click on a folder's disclosure: open or closed in the sidebar, the page unchanged.
  func didToggle(_ row: OutlineRow) {
    apply(Outline.toggled(row, state: state))
  }

  func didPress(_ key: OutlineKey) {
    didChoose(Outline.key(key, state: state, rows: rows), by: .arrowKey)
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

  /// The page stopped scrolling, or its text changed size. A late report, from a document no longer
  /// shown, is dropped.
  func didScroll(to offset: Double, in documentID: String) {
    if let shownItem, documentID == self.documentID {
      state.place = PagePlace(file: shownItem, offset: offset)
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

  /// He did something in the sidebar; showing something else goes on the trail.
  private func didChoose(_ next: WindowState, by way: Trail.Way) {
    if next.selection != state.selection {
      navigator.willSelect(next.selection, by: way)
    }

    apply(next)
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
    finder.didShow(documentID: documentID, isPage: content.showsPage)
    navigator.didShow()
  }

}

// MARK: - Text size

extension FolderWindowModel {
  /// How big the page's text is.
  var textSize: TextSize {
    state.textSize ?? .normal
  }

  /// Whether there's a page, and its text isn't the normal size already.
  var canResetTextSize: Bool {
    content.showsPage && !textSize.isNormal
  }

  func canChangeTextSize(_ step: TextSize.Step) -> Bool {
    content.showsPage && textSize.canMove(step)
  }

  func changeTextSize(_ step: TextSize.Step) {
    state.textSize = textSize.moved(step)
  }

  func resetTextSize() {
    state.textSize = .normal
  }
}
