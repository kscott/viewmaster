import Foundation
import ViewmasterCore
import WebKit

// MARK: - PageCoordinator

/// Loads pages, written ones from the app's Caches folder (never the viewed folder) and HTML files from their
/// own address; has Core say where a page may go; and tells the navigator and Find when one has loaded.
@MainActor
final class PageCoordinator: NSObject, WKNavigationDelegate {

  // MARK: Lifecycle

  init(
    finder: PageFinder,
    navigator: PageNavigator,
    caches: URL = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0],
  ) {
    self.finder = finder
    self.navigator = navigator

    pageFile = caches
      .appendingPathComponent(Bundle.main.bundleIdentifier ?? "com.kenscott.viewmaster", isDirectory: true)
      .appendingPathComponent("page-\(UUID().uuidString).html")

    super.init()

    dialogs.didAskForWindow = { [weak self] in _ = self?.isAllowed($0) }
  }

  // MARK: Internal

  let finder: PageFinder
  let navigator: PageNavigator

  /// Serves the page and its files to the web view (`PageAddress`).
  let files = PageFileHandler()

  /// Shows an HTML page's message boxes.
  let dialogs = PageDialogs()

  /// Makes the block an HTML file is loaded behind.
  var scriptBlock = ScriptBlock.rules

  var didScroll: ((_ position: PagePosition, _ documentID: PageID) -> Void)?

  /// What he last did in the page, until it has led somewhere.
  var lastAction: PageAction?

  /// The document whose page is in the web view; behind `shown` while a new one loads.
  private(set) var reportingID: PageID?

  func show(_ page: RenderedPage, in webView: WKWebView) {
    let change = page.change(from: shown)
    shown = page

    switch change {
    case .none:
      break
    case .update(let fragment):
      update(page, to: fragment, in: webView)
    case .load:
      hasReloaded = false
      load(page, in: webView)
    }
  }

  /// Changes the text's size in the page showing, and reports the place it's kept at, so the two are
  /// remembered together. A page still loading gets its size when it finishes (`didLoad`); until
  /// then the web view shows the page being left, which keeps its own.
  func resizeText(to textSize: TextSize, in webView: WKWebView) {
    guard textSize != self.textSize else {
      return
    }

    self.textSize = textSize
    resize("return viewmaster.setTextSize(size)", to: textSize.percent, in: webView)
  }

  /// The same for the picture on the page showing.
  func zoomPicture(to zoom: Zoom, in webView: WKWebView) {
    guard zoom != self.zoom else {
      return
    }

    self.zoom = zoom
    resize("return viewmaster.setZoom(size)", to: zoom.argument, in: webView)
  }

  /// The web view is going, and what this page left with it.
  func close(_ webView: WKWebView) {
    dialogs.close()

    for message in PageMessage.allCases {
      webView.configuration.userContentController
        .removeScriptMessageHandler(forName: message.rawValue, contentWorld: webView.scriptWorld)
    }

    try? FileManager.default.removeItem(at: pageFile)
  }

  func webView(
    _: WKWebView,
    decidePolicyFor action: WKNavigationAction,
    decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void,
  ) {
    decisionHandler(isAllowed(action) ? .allow : .cancel)
  }

  /// From here on, reports come from the new page; until now they were the old one's.
  func webView(_: WKWebView, didCommit _: WKNavigation?) {
    reportingID = shown?.id
    loadedID = nil
  }

  /// An HTML file has said before this that it can be seen.
  func webView(_ webView: WKWebView, didFinish _: WKNavigation?) {
    if loadedID == nil {
      didLoad(webView)
    }
  }

  func webView(_ webView: WKWebView, didFail _: WKNavigation?, withError _: any Error) {
    webView.isHidden = false
    navigator.window?.loader.didLoadPage(shown?.id)
  }

  /// The page he asked for never came. One that went somewhere by itself, or was replaced meanwhile, isn't it.
  func webView(_: WKWebView, didFailProvisionalNavigation navigation: WKNavigation?, withError error: any Error) {
    if let shown, navigation === loading {
      navigator.window?.didLosePage(shown, because: .unreadable(reason: error.localizedDescription))
    }
  }

  /// The Mac ends an idle page's process when memory is short, and that page just loads again. One that
  /// died while it was busy would only die again, and so would an HTML file's that was already loaded again,
  /// so the window says so.
  func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
    guard let shown, let window = navigator.window else {
      return
    }

    if window.loader.isPageBusy || (shown.drawing == .webFile && hasReloaded) {
      window.didLosePage(shown, because: .pageStopped)
    } else {
      hasReloaded = true
      window.loader.willReloadPage()
      load(shown, in: webView)
    }
  }

  /// The page can be seen. It goes to where it starts before it's first shown, so it isn't seen to jump.
  func didLoad(_ webView: WKWebView) {
    loadedID = reportingID
    finder.didLoadPage()

    navigator.didLoadPage(loadedID) { [weak webView] in
      webView?.isHidden = false
    }
  }

  /// Passes on where a page says it is; `documentID` is nil until the first one shows.
  func report(_ place: Any?, from documentID: PageID?) {
    if let documentID, let offset = PageOffset(reported: place) {
      didScroll?(.scrolled(offset), documentID)
    }
  }

  func follow(_ link: URL) {
    lastAction = nil

    if let shown {
      navigator.follow(link, from: shown.file)
    }
  }

  // MARK: Private

  private var shown: RenderedPage?

  /// The document whose page has finished loading; nil while one loads.
  private var loadedID: PageID?

  /// The address the web view was last sent to, and the load that did it.
  private var address: URL?
  private var loading: WKNavigation?

  /// Whether the page showing was loaded again because its process ended.
  private var hasReloaded = false

  private var textSize = TextSize.normal
  private var zoom = Zoom.automatic

  private let pageFile: URL

  private static func failurePage(_ error: any Error) -> String {
    "<p>Viewmaster couldn’t prepare the page: \(error.localizedDescription)</p>"
  }

  /// Does what Core says about a move the page makes: true lets it. A form that sends something is never
  /// his going somewhere.
  private func isAllowed(_ action: WKNavigationAction) -> Bool {
    guard let link = action.request.url, let address else {
      return false
    }

    let isHis = action.request.httpMethod == "GET" && lastAction?.led(to: link, at: .now) == true
    let isInFrame = action.targetFrame?.isMainFrame == false

    switch PageMove(to: link, from: address, isInFrame: isInFrame, isHis: isHis).answer {
    case .goAhead:
      return true

    case .jump:
      navigator.willJump(from: lastAction?.place.map(PagePosition.scrolled))
      lastAction = nil
      return true

    case .follow:
      follow(link)
      return false

    case .refuse:
      return false
    }
  }

  private func load(_ page: RenderedPage, in webView: WKWebView) {
    loadedID = nil
    lastAction = nil
    navigator.willLoadPage()
    dialogs.willLoadPage()

    switch page.contents {
    case .file:
      address = page.file
      loadFile(page, in: webView)

    case .built(let html, _):
      load(html, in: webView)
    }
  }

  private func load(_ html: String, in webView: WKWebView) {
    do {
      try FileManager.default.createDirectory(
        at: pageFile.deletingLastPathComponent(),
        withIntermediateDirectories: true,
      )

      try html.write(to: pageFile, atomically: true, encoding: .utf8)
    } catch {
      address = URL(string: "about:blank")
      loading = webView.loadHTMLString(Self.failurePage(error), baseURL: nil)
      return
    }

    let pageAddress = PageAddress.address(of: pageFile)
    address = pageAddress
    loading = webView.load(URLRequest(url: pageAddress))
  }

  private func update(_ page: RenderedPage, to fragment: String, in webView: WKWebView) {
    let script = "viewmaster.update(html); return true"

    webView.call(script, arguments: ["html": fragment]) { [weak self, weak webView] isUpdated in
      guard let self, let webView else { return }

      if isUpdated != nil {
        finder.didUpdatePage()
      } else {
        load(page, in: webView)
      }
    }
  }

  /// Runs `script` with `size` in the page showing, once it's loaded, and reports the place it gives back.
  private func resize(_ script: String, to size: Any, in webView: WKWebView) {
    guard let loadedID, loadedID == shown?.id, shown?.drawing == .built else {
      return
    }

    webView.call(script, arguments: ["size": size]) { [weak self] place in
      self?.report(place, from: loadedID)
    }
  }

}

// MARK: - Loading an HTML file

extension PageCoordinator {
  /// Loads the file once the block on what it can load is in place, unless he's gone on to another page.
  private func loadFile(_ page: RenderedPage, in webView: WKWebView) {
    Task { [weak self, weak webView, scriptBlock] in
      do {
        let rules = try await scriptBlock()

        guard let self, let webView, shown == page else {
          return
        }

        webView.configuration.userContentController.add(rules)
        loading = webView.loadFileURL(page.file, allowingReadAccessTo: URL(filePath: "/", directoryHint: .isDirectory))
      } catch {
        if let self, shown == page {
          navigator.window?.didLosePage(page, because: .unreadable(reason: error.localizedDescription))
        }
      }
    }
  }
}
