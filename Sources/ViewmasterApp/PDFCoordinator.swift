import PDFKit
import ViewmasterCore

/// Loads PDFs into the viewer, and tells the window what he does there: where he is, how large he has it, what
/// he selects, and the links he points at and clicks.
@MainActor
final class PDFCoordinator: NSObject {

  // MARK: Lifecycle

  init(finder: PageFinder, navigator: PageNavigator) {
    self.finder = finder
    self.navigator = navigator
  }

  // MARK: Internal

  var didScroll: ((_ position: PagePosition, _ documentID: PageID) -> Void)?

  func begin(with viewer: GuardedPDFView, theme: Theme) {
    let pdf = ShownPDF(viewer, theme: theme)
    self.viewer = viewer
    self.pdf = pdf
    finder.page = pdf
    navigator.page = pdf

    // Not seen until it's where it starts, so it isn't seen to jump.
    viewer.isHidden = true

    viewer.didClick = { [weak self] click in
      if let self, let shown, let link = click.link(in: shown.file) {
        navigator.follow(link, from: shown.file)
      }
    }

    viewer.didPoint = { [weak self] click in
      if let self {
        point(at: shown.flatMap { click?.link(in: $0.file) })
      }
    }

    let center = NotificationCenter.default
    center.addObserver(self, selector: #selector(didChangeScale), name: .PDFViewScaleChanged, object: viewer)
    center.addObserver(self, selector: #selector(didChangeSelection), name: .PDFViewSelectionChanged, object: viewer)
    center.addObserver(self, selector: #selector(didChangeScreen), name: NSWindow.didChangeScreenNotification, object: nil)
  }

  func show(_ page: RenderedPage) {
    guard page.change(from: shown) != .none, case .pdf(_, let data, let password) = page.contents else {
      return
    }

    // The next version starts where he is in this one.
    let isNextVersion = loadedID == page.id
    if isNextVersion {
      report()
    }

    shown = page
    loadedID = nil
    navigator.willLoadPage()
    pdf?.open(data: data, password: password)
    watchScrolling()
    viewer?.whenLaidOut { [weak self] in self?.didLoad(page, isNextVersion: isNextVersion) }
  }

  func zoom(to zoom: Zoom) {
    if loadedID != nil {
      pdf?.zoom(to: zoom)
    }
  }

  // MARK: Private

  /// How long he has to stop for before the window remembers where he is.
  private static let pause = Duration.milliseconds(150)

  private let finder: PageFinder
  private let navigator: PageNavigator

  private weak var viewer: GuardedPDFView?
  private var pdf: ShownPDF?
  private var shown: RenderedPage?

  /// The document that's ready; nil while one loads.
  private var loadedID: PageID?

  private var pagesInSight = [PDFPage]()
  private var pointedLink: URL?
  private var scrolling: Task<Void, Never>?

  private func didLoad(_ page: RenderedPage, isNextVersion: Bool) {
    guard page == shown else {
      return
    }

    loadedID = page.id
    checkPages()

    if isNextVersion {
      finder.didUpdatePage()
    } else {
      finder.didLoadPage()
    }

    navigator.didLoadPage(page.id) { [weak self] in
      self?.viewer?.isHidden = false
      self?.reportSize()
    }
  }

  /// The viewer makes its scroll view with its first document.
  private func watchScrolling() {
    guard let clip = viewer?.documentView?.enclosingScrollView?.contentView else {
      return
    }

    let center = NotificationCenter.default
    center.removeObserver(self, name: NSView.boundsDidChangeNotification, object: nil)
    clip.postsBoundsChangedNotifications = true
    center.addObserver(self, selector: #selector(didMove), name: NSView.boundsDidChangeNotification, object: clip)
  }

  private func report() {
    pdf?.position { [weak self] position in
      if let self, let position, let loadedID {
        didScroll?(position, loadedID)
      }
    }
  }

  private func reportSize() {
    if let percent = pdf?.drawnPercent, let loadedID {
      navigator.window?.didDraw(at: percent, in: loadedID)
    }
  }

  private func point(at link: URL?) {
    if link != pointedLink {
      pointedLink = link
      navigator.didPoint(at: link)
    }
  }

  @objc
  private func didMove() {
    checkPages()
    scrolling?.cancel()

    scrolling = Task { [weak self] in
      try? await Task.sleep(for: Self.pause)

      if !Task.isCancelled {
        self?.report()
      }
    }
  }

  @objc
  private func didChangeScale() {
    guard let loadedID else {
      return
    }

    if let zoom = pdf?.didChangeScale() {
      navigator.window?.didZoom(to: zoom, in: loadedID)
    }

    checkPages()
    reportSize()
  }

  /// PDFKit's own word that other pages can be seen comes late or not at all, so this asks after every move.
  private func checkPages() {
    let pages = viewer?.pagesInSight ?? []

    if pages != pagesInSight {
      pagesInSight = pages
      viewer?.closeForms()
      pdf?.didChangePages()
    }
  }

  @objc
  private func didChangeSelection() {
    finder.didChangeSelection(viewer?.currentSelection != nil)
  }

  @objc
  private func didChangeScreen(_ notification: Notification) {
    if let window = notification.object as? NSWindow, window === viewer?.window {
      pdf?.didChangeScreen()
      reportSize()
    }
  }

}
