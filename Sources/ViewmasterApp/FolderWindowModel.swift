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

  /// What the window shows: the selection, or the folder with nothing selected.
  var shownItem: URL? {
    state.selection ?? folder
  }

  /// Which document he chose, so a new file can be told from an edit to the same one.
  var documentID: PageID? {
    shownItem.map { PageID(item: $0, form: form) }
  }

  /// What's selected, as the sidebar lists it; nil for the opened folder, or when it's gone.
  var selectedItem: FolderItem? {
    state.selection.flatMap { tree?.item(at: $0) ?? reader.item(at: $0) }
  }

  /// The file the page showing was made from.
  var pageFile: URL? {
    page?.file
  }

  /// Where Ken last was on the page showing, which a relaunch goes back to; a source has no place.
  var place: PageStart? {
    guard !isShowingSource else {
      return nil
    }

    return state.place?.offset(for: shownItem).map { .place(offset: $0, size: textSize) }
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
    state = window.state
    content = .notReadYet
    form = .page
    isPaneStale = false
    navigator.begin(at: state.selection, start: nil)
    read(window.folder)
  }

  /// Shows `item`, as a link or the trail asks; nil is the opened folder. The sidebar opens down to it.
  /// `zoom` is how a picture was left; nil leaves it as it opens.
  func select(_ item: URL?, zoom: PictureZoom? = nil) {
    var next = state
    next.selection = item.map { tree?.item(at: $0)?.url ?? $0 }

    if let zoom {
      next.zoom = zoom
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
  private let reader = FolderReader()

  /// The opened folder on disk; nil in an empty window.
  private var opened: OpenedFolder?

  /// The pane's item changed on disk; it's shown again once the changed folders are read.
  private var isPaneStale = false

  /// The document `content` was made for; behind `documentID` until the next is ready.
  private var contentID: PageID?

  /// How large the page last said its picture is drawn, and which document's page that was.
  private var drawn: (id: PageID, percent: Double)?

  private var tree: FolderTree? {
    opened?.tree
  }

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
    rows = Outline.rows(tree: opened.tree, expanded: state.expanded)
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

    let work = { @Sendable [selection = state.selection, form, tree, reader, theme] in
      SelectionPreview.content(for: selection, form: form, in: tree, reader: reader, theme: theme)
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

  // MARK: Internal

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

  /// The page's process died while it was busy.
  func didStopPage(_ page: RenderedPage) {
    loader.didStopPage()
    content = .problem(PaneProblem(itemName: page.file.lastPathComponent, kind: .pageStopped))
    finder.didShow(documentID: documentID, isPage: false)
  }

  // MARK: Private

  private var page: RenderedPage? {
    switch content {
    case .page(let page):
      page
    default:
      nil
    }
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
