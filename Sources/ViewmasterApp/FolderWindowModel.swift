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
    content = folder == nil ? .noFolderOpen : .notReadYet
    navigator.window = self
    navigator.begin(at: state.selection, start: start)
    read(folder)
  }

  // MARK: Internal

  /// This window's search in the page the pane shows.
  let finder: PageFinder

  /// This window's links, and Back and Forward.
  let navigator = PageNavigator()

  /// Makes what the pane shows, in the background.
  let loader = PaneLoader()

  let reader = FolderReader()

  /// Told whenever the folder or what the window remembers changes, so the open windows can be stored.
  @ObservationIgnored var didChange: (() -> Void)?

  /// Slides the sidebar in or out; the window's split sets it, and reports back when it has.
  @ObservationIgnored var toggleSidebar: (() -> Void)?

  private(set) var rows = [OutlineRow]()

  /// What the pane shows; behind the selection until the next thing is ready.
  private(set) var content: PaneContent

  /// Whether the pane shows the selection's page or its source, which lasts until he goes elsewhere.
  private(set) var form = PageID.Form.page

  /// Where he was on the page when he switched to its source.
  @ObservationIgnored private(set) var pagePlace: PageStart?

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

  /// What's been read of the opened folder; nil in an empty window.
  var tree: FolderTree? {
    opened?.tree
  }

  /// Opens another folder in this window, showing what `window` has selected, or the folder's top
  /// (spec clarification 2).
  func open(_ window: OpenFolders.Window) {
    folder = window.folder
    state = window.state
    content = .notReadYet
    form = .page
    isPaneStale = false
    navigator.begin(at: state.selection, start: nil)
    read(window.folder)
  }

  /// Shows `item`, as a link or the trail asks; nil is the opened folder. The sidebar opens down to it.
  /// `stop` says how it was zoomed when he left it; nil leaves it as it opens.
  func select(_ item: URL?, asLeftAt stop: Trail.Stop? = nil) {
    var next = state
    next.selection = item.map { tree?.item(at: $0)?.url ?? $0 }

    if let stop {
      next.zoom = stop.zoom
      next.pageZoom = stop.pageZoom
    }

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

  /// View > Show Hidden Files, and Hide. The page stays, though it may be a hidden file's; only a
  /// folder's counts, or a page still being made, are made again (spec 010, FR-006, FR-009).
  func toggleHiddenItems() {
    var next = state
    next.showsHiddenItems.toggle()
    apply(next)

    if content.countsItems || contentID != documentID {
      showSelection()
    }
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

  /// The page stopped scrolling, or its text or picture changed size. A late report, from a document no
  /// longer shown, is dropped.
  func didScroll(to offset: PageOffset, in documentID: PageID) {
    if let shownItem, documentID == self.documentID, !isShowingSource {
      state.place = PagePlace(file: shownItem, offset: offset)
    }
  }

  // MARK: Private

  private let theme: Result<ThemeFiles, PaneProblem>

  /// The opened folder on disk; nil in an empty window.
  private var opened: OpenedFolder?

  /// The pane's item changed on disk; it's shown again once the changed folders are read.
  private var isPaneStale = false

  /// The document `content` was made for; behind `documentID` until the next is ready.
  private var contentID: PageID?

  /// How large the page last said its picture is drawn, and which document's page that was.
  private var drawn: (id: PageID, percent: Double)?

  /// Starts on `folder`; the one before, its reads and its watcher go as it's released.
  private func read(_ folder: URL?) {
    opened?.didRead = nil
    opened = folder.map { OpenedFolder(root: $0, reader: reader) }
    opened?.didRead = { [weak self] in self?.loadOutline() }
    opened?.didChange = { [weak self] in self?.didChangeOnDisk($0) }
    opened?.watch()
    loadOutline()
    showSelection()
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
      form = .page
      showSelection()
    }
  }

  /// Draws what's read so far, then reads what the outline needs next in the background, until nothing
  /// is left.
  private func loadOutline() {
    guard let opened else {
      rows = []
      return
    }

    state = state.reconciled(with: opened.tree)
    rows = Outline.rows(tree: opened.tree, expanded: state.expanded, showingHidden: state.showsHiddenItems)
    opened.read(Outline.foldersToLoad(state: state, tree: opened.tree))

    if !opened.isReading {
      showSelectionIfStale()
    }
  }

  private func didChangeOnDisk(_ paths: [String]) {
    let isAffected = opened?.note(paths, selection: state.selection) == true
    isPaneStale = isPaneStale || isAffected
    loadOutline()
  }

  private func showSelectionIfStale() {
    guard isPaneStale else {
      return
    }

    isPaneStale = false
    showSelection()
  }

  /// Has the selection's content made in the background; what's showing stays until it's ready.
  private func showSelection() {
    if documentID != contentID {
      navigator.didShow()
    }

    let work = { @Sendable [state, form, tree, reader, theme] in
      SelectionPreview.content(
        for: state.selection,
        form: form,
        showingHidden: state.showsHiddenItems,
        in: tree,
        reader: reader,
        theme: theme,
      )
    }

    loader.load(documentID, work: work) { [weak self, reads = opened?.reads] content in
      self?.didMake(content, afterReads: reads)
    }
  }

  /// A selection whose folders weren't read yet is shown again once the reads land, or now if they did
  /// meanwhile.
  private func didMake(_ content: PaneContent, afterReads reads: Int?) {
    // Made again because something near it changed, it's usually just as it was.
    if documentID == contentID, content != self.content {
      navigator.didShow()
    }

    self.content = content
    contentID = documentID
    finder.didShow(documentID: documentID, isPage: content.showsPage)

    if content == .notReadYet {
      isPaneStale = true

      if opened?.isReading == false, reads != opened?.reads {
        showSelectionIfStale()
      }
    }
  }

}

// MARK: - Page or source

extension FolderWindowModel {

  var isShowingSource: Bool {
    form == .source
  }

  /// Whether what's showing has a source to switch to, or back from.
  var canToggleSource: Bool {
    page?.hasSource == true && page?.id == documentID
  }

  /// View > Show Source, and back to the same place on the page.
  func toggleSource() {
    if isShowingSource {
      showPage(at: pagePlace)
    } else {
      pagePlace = place
      form = .source
      showSelection()
    }
  }

  /// From the source, back to the page.
  func showPage(at start: PageStart?) {
    navigator.willStart(at: start)
    form = .page
    showSelection()
  }

  /// The page never came, or its process died while it was busy.
  func didLosePage(_ page: RenderedPage, because kind: PaneProblem.Kind) {
    loader.didStopPage()
    content = .problem(PaneProblem(itemName: page.file.lastPathComponent, kind: kind))
    finder.didShow(documentID: documentID, isPage: false)
  }

}

// MARK: - Size

extension FolderWindowModel {

  // MARK: Internal

  /// How big the page's text is.
  var textSize: TextSize {
    state.textSize ?? .normal
  }

  /// How large the picture is drawn.
  var zoom: PictureZoom {
    state.zoom ?? .automatic
  }

  /// How far the HTML page is zoomed.
  var pageZoom: TextSize {
    state.pageZoom ?? .normal
  }

  /// What the size items change on the page showing; nil without one.
  var sizing: PageSizing? {
    page?.sizing
  }

  func canResize(_ command: SizeCommand) -> Bool {
    resized(command) != nil
  }

  func resize(_ command: SizeCommand) {
    if let next = resized(command) {
      state = next
    }
  }

  /// The page drew its picture, at this percentage of its full size.
  func didDrawPicture(at percent: Double, in documentID: PageID) {
    drawn = (documentID, percent)
  }

  // MARK: Private

  /// Nil when the command would change nothing, or the page isn't yet what he chose.
  private func resized(_ command: SizeCommand) -> WindowState? {
    guard let page, page.id == documentID else {
      return nil
    }

    let drawnPercent = drawn?.id == page.id ? drawn?.percent : nil
    return command.applied(to: state, sizing: page.sizing, drawnPercent: drawnPercent)
  }

}
