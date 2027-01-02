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
    loader: PaneLoader = PaneLoader(),
  ) {
    self.loader = loader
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
  let loader: PaneLoader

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

  /// How large the page last said its picture or PDF is drawn, and which document's page that was.
  private(set) var drawn: (id: PageID, percent: Double)?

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
  /// `stop` says how it was zoomed, and whether it had thumbnails, when he left it; nil leaves it as it opens.
  func select(_ item: URL?, asLeftAt stop: Trail.Stop? = nil) {
    var next = state
    next.selection = item.map { tree?.item(at: $0)?.url ?? $0 }

    if let stop {
      next.zoom = stop.zoom
      next.pageZoom = stop.pageZoom
      next.showsThumbnails = stop.showsThumbnails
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
  func didScroll(to position: PagePosition, in documentID: PageID) {
    if let shownItem, documentID == self.documentID, !isShowingSource {
      state.place = PagePlace(file: shownItem, position: position)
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

  private let keeper = PageKeeper()

  /// The password he just gave, until it has opened the PDF or he's gone elsewhere.
  @ObservationIgnored private var enteredPassword: String?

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
      enteredPassword = nil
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

    let password = enteredPassword ?? PDFPasswords.shared.password(for: state.selection)

    let work = { @Sendable [state, form, tree, reader, theme] in
      SelectionPreview.content(
        for: state.selection,
        form: form,
        showingHidden: state.showsHiddenItems,
        password: password,
        in: tree,
        reader: reader,
        theme: theme,
      )
    }

    keeper.cancelRetry()

    loader.load(documentID, work: work, isWanted: { [weak self] in self?.isWanted($0) == true }) {
      [weak self, reads = opened?.reads] content in
      self?.didMake(content, afterReads: reads)
    }
  }

  /// Not when the PDF showing is better kept a moment longer.
  private func isWanted(_ content: PaneContent) -> Bool {
    guard documentID == contentID else {
      keeper.reset()
      return true
    }

    return !keeper.keeps(self.content, over: content) { [weak self] in self?.showSelection() }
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
    keepPassword()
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

// MARK: - Changing size

extension FolderWindowModel {

  func resize(_ command: SizeCommand) {
    if let next = resized(command) {
      state = next
    }
  }

  /// The page drew its picture or its PDF, at this percentage of its full size.
  func didDraw(at percent: Double, in documentID: PageID) {
    drawn = (documentID, percent)
  }

  /// He pinched the page to another size.
  func didZoom(to zoom: Zoom, in documentID: PageID) {
    if documentID == self.documentID {
      state.zoom = zoom
    }
  }

}

// MARK: - PDFs

extension FolderWindowModel {

  // MARK: Internal

  /// View > Show Thumbnails, and Hide.
  func toggleThumbnails() {
    state.showsThumbnails.toggle()
  }

  /// He gave a password for the PDF that asks for one.
  func didEnter(password: String) {
    enteredPassword = password
    showSelection()
  }

  // MARK: Private

  /// Remembers the password that opened the PDF, for every window, until he quits.
  private func keepPassword() {
    if let file = state.selection, case .pdf(_, _, let password?) = page?.contents {
      PDFPasswords.shared.keep(password, for: file)
      enteredPassword = nil
    }
  }

}
