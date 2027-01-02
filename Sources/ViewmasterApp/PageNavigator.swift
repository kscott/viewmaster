import AppKit
import Observation
import ViewmasterCore

/// One window's way around: does what Core says a clicked link leads to, keeps the trail that Back
/// and Forward move through, and starts each page at its place. Asks Core; decides nothing.
@MainActor
@Observable
final class PageNavigator {

  // MARK: Internal

  /// The page it asks for its place, and moves; nil until the pane has had one.
  @ObservationIgnored var page: (any ShownPage)?

  /// The window it moves around in, which owns it.
  @ObservationIgnored weak var window: FolderWindowModel?

  /// Told to show something in another window, and where its page starts.
  @ObservationIgnored var openWindow: ((OpenFolders.Window, PageStart) -> Void)?

  /// Where links that aren't Viewmaster's go.
  @ObservationIgnored var otherApps = OtherApps()

  /// The path to what's showing; empty with no folder open.
  var path: [PathPart] {
    guard let window, let root = window.folder else {
      return []
    }

    return PathPart.parts(root: root, item: window.selectedItem)
  }

  /// What the status bar says; nil with nothing to say.
  var statusLine: StatusLine? {
    guard let window, let root = window.folder else {
      return nil
    }

    return StatusLine(
      root: root,
      page: window.pageFile,
      pointingAt: pointedLink,
      message: message,
      home: home,
    )
  }

  /// Whether the pane shows a page, which gives the toolbar its color.
  var isShowingPage: Bool {
    window?.pageFile != nil
  }

  /// A window opens on `item`, or another folder opens in it: the trail starts there.
  func begin(at item: URL?, start: PageStart?) {
    trail = Trail(item: item)
    self.start = start
  }

  func canGo(_ direction: Trail.Direction) -> Bool {
    trail.next(direction) != nil
  }

  /// Back or Forward, to the place he left. Something gone from the disk is said, and forgotten, so
  /// the next press gets past it.
  func go(_ direction: Trail.Direction) {
    guard let window, let root = window.folder, let stop = trail.next(direction) else {
      return
    }

    guard reader.item(at: stop.item ?? root) != nil else {
      trail.forget(direction)
      message = StatusLine.missing(stop.item ?? root, root: root, home: home)
      return
    }

    leave()
    trail.go(direction)
    move(to: stop.item, start: stop.start, asLeftAt: stop)
  }

  /// The sidebar is about to show something else.
  func willSelect(_ item: URL?, by way: Trail.Way) {
    leave()
    trail.visit(item, by: way, at: .now)
    start = nil
  }

  /// A link in the note `page` was clicked.
  func follow(_ link: URL, from page: URL) {
    guard let root = window?.folder else {
      return
    }

    switch LinkTarget(link: link, page: page, root: root, reader: reader) {
    case .heading(let id):
      jump(to: .heading(id: id))

    case .top:
      jump(to: .top)

    case .show(let item, let heading):
      show(item, start: PageStart(heading: heading))

    case .newWindow(let folder, let selection, let heading):
      openWindow?(.init(folder: folder, state: WindowState(selection: selection)), PageStart(heading: heading))

    case .openInApp(let url):
      if !otherApps.open(url) {
        message = StatusLine.noApp(for: url)
      }

    case .showInFinder(let file):
      otherApps.showInFinder(file)

    case .missing(let file):
      message = StatusLine.missing(file, root: root, home: home)

    case .gitFile:
      message = GitFiles.explanation
    }
  }

  /// A folder in the status bar's path was double-clicked.
  func didOpen(_ folder: URL) {
    show(folder == window?.folder ? nil : folder, start: .top)
  }

  /// `item` was asked for from outside the window. Showing already, it stays where he's reading, unless
  /// a link names a heading in it.
  func didAsk(for item: URL, start: PageStart) {
    if item.path != window?.shownItem?.path || start != .top {
      show(item, start: start)
    }
  }

  /// The pointer is on a link, or on none. A message stays until he points at another link.
  func didPoint(at link: URL?) {
    pointedLink = link

    if link != nil {
      message = nil
    }
  }

  /// The pane shows something else, or what it shows changed: what the status bar said was about the page
  /// before (spec 006).
  func didShow() {
    pointedLink = nil
    message = nil
  }

  /// The page goes to another place in itself. An HTML page goes there by itself at his click, and by the time
  /// it could be asked it has gone, so `place` is where it was then.
  func willJump(from place: PagePosition? = nil) {
    leave(from: place)
    trail.jump()
  }

  /// A page starts loading; until it has, there's nothing to ask or move.
  func willLoadPage() {
    loadedID = nil
  }

  /// A page finished loading: it goes to where it starts, and then `completion` can show it.
  func didLoadPage(_ documentID: PageID?, completion: @escaping @MainActor () -> Void) {
    loadedID = documentID

    let finish = { @MainActor [weak window] in
      completion()
      window?.loader.didLoadPage(documentID)
    }

    guard let window, documentID == window.documentID else {
      finish()
      return
    }

    let start = start ?? window.place ?? .top
    self.start = nil

    if start == .top, window.textSize.isNormal, window.zoom == .automatic {
      finish()
    } else {
      page?.start(at: start, showing: window.textSize, zoom: window.zoom, completion: finish)
    }
  }

  /// The next page to load starts at `start`, not where the window remembers.
  func willStart(at start: PageStart?) {
    self.start = start
  }

  // MARK: Private

  private var trail = Trail()
  private var message: String?
  private var pointedLink: URL?

  /// Where the page now loading starts, when a link or the trail says.
  @ObservationIgnored private var start: PageStart?

  /// The document whose page has loaded; nil while one loads.
  @ObservationIgnored private var loadedID: PageID?

  private let reader = FolderReader()
  private let home = FileManager.default.homeDirectoryForCurrentUser

  private var isPageLoaded: Bool {
    loadedID != nil && loadedID == window?.documentID
  }

  private func show(_ item: URL?, start: PageStart) {
    guard item?.path != window?.state.selection?.path else {
      jump(to: start)
      return
    }

    leave()
    trail.visit(item, by: .click, at: .now)
    move(to: item, start: start)
  }

  /// Somewhere else in the page showing.
  private func jump(to start: PageStart) {
    willJump()
    move(to: window?.state.selection, start: start)
  }

  /// Shows `item` from `start`, zoomed as it was at `stop`; within the page showing that's a scroll, not a
  /// reload.
  private func move(to item: URL?, start: PageStart, asLeftAt stop: Trail.Stop? = nil) {
    guard let window else {
      return
    }

    let isShowing = item?.path == window.state.selection?.path

    if isShowing, window.isShowingSource {
      window.showPage(at: start)
    } else if isShowing, isPageLoaded {
      page?.start(at: start, showing: window.textSize, zoom: window.zoom) { }
    } else {
      self.start = start
      window.select(item, asLeftAt: stop)
    }
  }

  /// Keeps the place he's leaving: the last one the page reported, then its answer, which comes
  /// before the page is replaced (research). A page still loading leaves the stop's place alone. Leaving
  /// a file's source keeps the place he had on its page. A `known` place needs no asking.
  private func leave(from known: PagePosition? = nil) {
    guard let window, isPageLoaded else {
      return
    }

    let left = trail.current.id
    let zoom = window.zoom
    let pageZoom = window.pageZoom
    let showsThumbnails = window.state.showsThumbnails

    let leave = { @MainActor [weak self] (position: PagePosition, size: TextSize) in
      self?.trail.leave(
        left,
        at: position,
        size: size,
        zoom: zoom,
        pageZoom: pageZoom,
        showsThumbnails: showsThumbnails,
      )
    }

    if window.isShowingSource {
      if case .place(let position, let size) = window.pagePlace {
        leave(position, size)
      }

      return
    }

    let size = window.textSize

    if let position = known ?? window.state.place?.position {
      leave(position, size)
    }

    guard known == nil else {
      return
    }

    page?.position { position in
      if let position {
        leave(position, size)
      }
    }
  }

}
