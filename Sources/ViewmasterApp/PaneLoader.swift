import Observation
import ViewmasterCore

/// Has one window's pane made off the main thread: drops an answer he's no longer waiting for, and says
/// when he's been waiting long enough for a spinner (spec 007, FR-013).
@MainActor
@Observable
final class PaneLoader {

  // MARK: Lifecycle

  /// `run` does the work it's given, off the main thread unless a test has other plans.
  init(run: @escaping @MainActor (_ work: @Sendable () -> PaneContent) async -> PaneContent = PaneLoader.running) {
    self.run = run
  }

  // MARK: Internal

  /// Whether a spinner covers the pane: what he chose is taking a while.
  private(set) var isWaiting = false

  /// Whether the page can be read, but its colors are taking a while.
  private(set) var isColoringSlowly = false

  /// Which view of a page the pane uses. A web view left while its page is still busy would hold up the next
  /// page, so that page gets a new one (research). Anything but a page Viewmaster wrote always has one of its
  /// own, set up another way; an HTML file's script may be stuck without anyone knowing (spec 011, FR-016).
  private(set) var pageViewID = 0

  /// The page is still loading, or being colored.
  var isPageBusy: Bool {
    isLoadingPage || isColoring
  }

  /// Runs `work` in the background for the document `id`, in place of any earlier request. The same
  /// document again is an update, which shows no spinner. `completion` isn't called for an answer that
  /// `isWanted` turns down: what's showing stays.
  func load(
    _ id: PageID?,
    work: @escaping @Sendable () -> PaneContent,
    isWanted: @escaping @MainActor (PaneContent) -> Bool,
    completion: @escaping @MainActor (PaneContent) -> Void,
  ) {
    request?.cancel()

    if id != requestedID {
      requestedID = id
      startWaiting()
    }

    request = Task {
      let content = await run(work)
      if !Task.isCancelled, isWanted(content) {
        willShow(content)
        completion(content)
      }
    }
  }

  /// The page is loading again after its process went away while idle.
  func willReloadPage() {
    isLoadingPage = true
  }

  func didLoadPage(_ id: PageID?) {
    guard id == shownID else {
      return
    }

    isLoadingPage = false

    if shownID == requestedID {
      stopWaiting()
    }
  }

  func didChangeColoring(isBusy: Bool) {
    isColoring = isBusy
    coloringDelay?.cancel()
    isColoringSlowly = false

    if isBusy {
      coloringDelay = afterDelay { $0.isColoringSlowly = true }
    }
  }

  /// The page's process died: there's no page anymore.
  func didStopPage() {
    shownID = nil
    isLoadingPage = false
    didChangeColoring(isBusy: false)
    stopWaiting()
  }

  // MARK: Private

  private let run: @MainActor (_ work: @Sendable () -> PaneContent) async -> PaneContent

  @ObservationIgnored private var request: Task<Void, Never>?
  @ObservationIgnored private var waitingDelay: Task<Void, Never>?
  @ObservationIgnored private var coloringDelay: Task<Void, Never>?

  /// The document last asked for.
  @ObservationIgnored private var requestedID: PageID?

  /// The document whose page the web view has, or is loading; nil when the pane isn't a page.
  @ObservationIgnored private var shownID: PageID?

  /// What draws that page.
  @ObservationIgnored private var shownDrawing = PageDrawing.built

  @ObservationIgnored private var isLoadingPage = false
  @ObservationIgnored private var isColoring = false

  @concurrent
  private nonisolated static func running(_ work: @Sendable () -> PaneContent) async -> PaneContent {
    work()
  }

  private func willShow(_ content: PaneContent) {
    switch content {
    case .page(let page) where page.id == shownID && page.drawing == shownDrawing:
      if !isLoadingPage {
        stopWaiting()
      }

    case .page(let page):
      if isPageBusy || page.drawing != .built || shownDrawing != .built {
        pageViewID += 1
      }

      shownID = page.id
      shownDrawing = page.drawing
      isLoadingPage = true
      didChangeColoring(isBusy: false)

    case .notReadYet:
      // Asked for again once its folder is read; he's still waiting.
      break

    case .folderPlaceholder,
         .noPreview,
         .locked,
         .problem,
         .noFolderOpen:
      didStopPage()
    }
  }

  private func startWaiting() {
    waitingDelay?.cancel()
    waitingDelay = afterDelay { $0.isWaiting = true }
  }

  private func stopWaiting() {
    waitingDelay?.cancel()
    isWaiting = false
  }

  private func afterDelay(_ action: @escaping @MainActor (PaneLoader) -> Void) -> Task<Void, Never> {
    Task { [weak self] in
      try? await Task.sleep(for: RenderLimits.spinnerDelay)

      if let self, !Task.isCancelled {
        action(self)
      }
    }
  }

}
