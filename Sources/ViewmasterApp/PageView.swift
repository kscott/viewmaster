import AppKit
import SwiftUI
import ViewmasterCore
import WebKit

// MARK: - PageView

/// Shows a rendered page in a web view; the same document updates in place to keep its scroll.
struct PageView: NSViewRepresentable {
  /// The page to show. Another ID loads a fresh page; the same one updates in place.
  let page: RenderedPage

  /// Whether the page is what he chose last; until the next one is ready, it isn't, and the text size
  /// is already the next one's.
  let isCurrent: Bool

  /// How big the page's text is.
  let textSize: TextSize

  /// How large the page's picture is drawn.
  let zoom: PictureZoom

  /// How much of the web view the title bar and the status bar cover: the page starts below one and
  /// ends above the other. WebKit works that out by itself only for the title bar.
  let covered: EdgeInsets

  /// Told where the page is once scrolling stops or its text or picture changes size, and which
  /// document's page it was.
  let didScroll: (_ offset: PageOffset, _ documentID: PageID) -> Void

  /// Looks in the page; told when it loads, changes, or has something selected.
  let finder: PageFinder

  /// Follows the page's links, and moves a fresh page to where it starts.
  let navigator: PageNavigator

  static func dismantleNSView(_: WKWebView, coordinator: PageCoordinator) {
    coordinator.removePageFile()
  }

  func makeCoordinator() -> PageCoordinator {
    PageCoordinator(finder: finder, navigator: navigator)
  }

  func makeNSView(context: Context) -> WKWebView {
    let configuration = WKWebViewConfiguration()
    configuration.setURLSchemeHandler(context.coordinator.files, forURLScheme: PageAddress.scheme)

    for message in PageMessage.allCases {
      configuration.userContentController.add(context.coordinator, name: message.rawValue)
    }

    let webView = WKWebView(frame: .zero, configuration: configuration)
    webView.navigationDelegate = context.coordinator
    finder.script.page = webView
    navigator.script.page = webView

    // A new web view backs itself in white and can show it before the first page draws, so it's
    // hidden until the first page finishes. Its backing color stays WebKit's own, the page's,
    // because that's what shows through the title bar (research R10).
    webView.isHidden = true
    return webView
  }

  func updateNSView(_ webView: WKWebView, context: Context) {
    context.coordinator.didScroll = didScroll

    if webView.obscuredContentInsets.top != covered.top || webView.obscuredContentInsets.bottom != covered.bottom {
      webView.obscuredContentInsets = NSEdgeInsets(top: covered.top, left: 0, bottom: covered.bottom, right: 0)
    }

    context.coordinator.show(page, in: webView)

    if isCurrent {
      context.coordinator.resizeText(to: textSize, in: webView)
      context.coordinator.zoomPicture(to: zoom, in: webView)
    }
  }
}

// MARK: - PageMessage

/// What the page's scripts post to the app.
private enum PageMessage: String, CaseIterable {
  /// Scrolling stopped.
  case scroll = "viewmasterScroll"

  /// Something is selected on the page, or no longer is.
  case selection = "viewmasterSelection"

  /// The pointer is on a link, or no longer is.
  case link = "viewmasterLink"

  /// A `file:` link was clicked, which WebKit drops without asking.
  case fileLink = "viewmasterFileLink"

  /// Coloring a long file started, or is over.
  case coloring = "viewmasterColoring"

  /// The picture was drawn at another size.
  case picture = "viewmasterPicture"
}

// MARK: - PageCoordinator

/// Loads pages from the app's Caches folder (never the viewed folder), hands every link to the
/// navigator, and passes on what the page reports: scrolling, selecting, the link pointed at, and to
/// Find that it loaded or changed.
@MainActor
final class PageCoordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {

  // MARK: Lifecycle

  init(finder: PageFinder, navigator: PageNavigator) {
    self.finder = finder
    self.navigator = navigator
  }

  // MARK: Internal

  /// Serves the page and its files to the web view (`PageAddress`).
  let files = PageFileHandler()

  var didScroll: ((_ offset: PageOffset, _ documentID: PageID) -> Void)?

  func show(_ page: RenderedPage, in webView: WKWebView) {
    defer { shown = page }

    guard let shown, shown.id == page.id else {
      load(page, in: webView)
      return
    }

    guard shown.fragment != page.fragment else {
      return
    }

    update(page, in: webView)
  }

  /// Changes the text's size in the page showing, and reports the place it's kept at, so the two are
  /// remembered together. A page still loading gets its size when it finishes (`didFinish`); until
  /// then the web view shows the page being left, which keeps its own.
  func resizeText(to textSize: TextSize, in webView: WKWebView) {
    guard textSize != self.textSize else {
      return
    }

    self.textSize = textSize
    resize("return viewmaster.setTextSize(size)", to: textSize.percent, in: webView)
  }

  /// The same for the picture on the page showing.
  func zoomPicture(to zoom: PictureZoom, in webView: WKWebView) {
    guard zoom != self.zoom else {
      return
    }

    self.zoom = zoom
    resize("return viewmaster.setZoom(size)", to: zoom.argument, in: webView)
  }

  func removePageFile() {
    try? FileManager.default.removeItem(at: pageFile)
  }

  /// Anything but the app's own page is a link, clicked or opened from its menu, and never loads here.
  func webView(
    _: WKWebView,
    decidePolicyFor action: WKNavigationAction,
    decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void,
  ) {
    guard let link = action.request.url, !isOwnPage(link) || action.navigationType == .linkActivated else {
      decisionHandler(.allow)
      return
    }

    decisionHandler(.cancel)
    follow(link)
  }

  /// From here on, reports come from the new page; until now they were the old one's.
  func webView(_: WKWebView, didCommit _: WKNavigation?) {
    reportingID = shown?.id
  }

  /// The page goes to where it starts before it's first shown, so it isn't seen to jump.
  func webView(_ webView: WKWebView, didFinish _: WKNavigation?) {
    loadedID = reportingID
    finder.didLoadPage()

    navigator.didLoadPage(loadedID) { [weak webView] in
      webView?.isHidden = false
    }
  }

  func userContentController(_: WKUserContentController, didReceive message: WKScriptMessage) {
    let body = message.body as? [String: Any]
    let link = (body?["href"] as? String).flatMap(URL.init(string:))

    switch PageMessage(rawValue: message.name) {
    case .scroll:
      report(body, from: reportingID)

    case .selection:
      finder.didChangeSelection(body?["isSelected"] as? Bool ?? false)

    case .link:
      navigator.didPoint(at: link)

    case .fileLink:
      link.map(follow)

    case .coloring:
      let isBusy = body?["isBusy"] as? Bool ?? false
      navigator.window?.loader.didChangeColoring(isBusy: isBusy)

      // The colors replaced the text Find was looking in.
      if !isBusy {
        finder.didUpdatePage()
      }

    case .picture:
      if let reportingID, let percent = body?["percent"] as? Double {
        navigator.window?.didDrawPicture(at: percent, in: reportingID)
      }

    case nil:
      break
    }
  }

  func webView(_ webView: WKWebView, didFail _: WKNavigation?, withError _: any Error) {
    webView.isHidden = false
    navigator.window?.loader.didLoadPage(shown?.id)
  }

  /// The Mac ends an idle page's process when memory is short, and that page just loads again. One that
  /// died while it was busy would only die again, so the window says so.
  func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
    guard let shown, let window = navigator.window else {
      return
    }

    if window.loader.isPageBusy {
      window.didStopPage(shown)
    } else {
      window.loader.willReloadPage()
      load(shown, in: webView)
    }
  }

  // MARK: Private

  private let finder: PageFinder
  private let navigator: PageNavigator

  private var shown: RenderedPage?

  /// The document whose page is in the web view; behind `shown` while a new one loads.
  private var reportingID: PageID?

  /// The document whose page has finished loading; nil while one loads.
  private var loadedID: PageID?

  private var textSize = TextSize.normal
  private var zoom = PictureZoom.automatic

  private let pageFile = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
    .appendingPathComponent(Bundle.main.bundleIdentifier ?? "com.kenscott.viewmaster", isDirectory: true)
    .appendingPathComponent("page-\(UUID().uuidString).html")

  private static func failurePage(_ error: any Error) -> String {
    "<p>Viewmaster couldn’t prepare the page: \(error.localizedDescription)</p>"
  }

  private func load(_ page: RenderedPage, in webView: WKWebView) {
    loadedID = nil
    navigator.willLoadPage()

    do {
      try FileManager.default.createDirectory(
        at: pageFile.deletingLastPathComponent(),
        withIntermediateDirectories: true,
      )

      try page.html.write(to: pageFile, atomically: true, encoding: .utf8)
    } catch {
      webView.loadHTMLString(Self.failurePage(error), baseURL: nil)
      return
    }

    webView.load(URLRequest(url: PageAddress.address(of: pageFile)))
  }

  private func update(_ page: RenderedPage, in webView: WKWebView) {
    guard let argument = try? String(data: JSONEncoder().encode(page.fragment), encoding: .utf8) else {
      load(page, in: webView)
      return
    }

    webView.evaluateJavaScript("viewmaster.update(\(argument))") { [weak self, weak webView] _, error in
      guard let self, let webView else { return }

      if error == nil {
        finder.didUpdatePage()
      } else {
        load(page, in: webView)
      }
    }
  }

  /// Runs `script` with `size` in the page showing, once it's loaded, and reports the place it gives back.
  private func resize(_ script: String, to size: Any, in webView: WKWebView) {
    guard let loadedID, loadedID == shown?.id else {
      return
    }

    webView.call(script, arguments: ["size": size]) { [weak self] place in
      self?.report(place, from: loadedID)
    }
  }

  /// Passes on where a page says it is; `documentID` is nil until the first one shows.
  private func report(_ place: Any?, from documentID: PageID?) {
    if let documentID, let offset = PageOffset(reported: place) {
      didScroll?(offset, documentID)
    }
  }

  private func follow(_ link: URL) {
    if let shown {
      navigator.follow(link, from: shown.file)
    }
  }

  /// The page file, or the blank address of the page that says it couldn't be written.
  private func isOwnPage(_ address: URL) -> Bool {
    address.scheme == "about" || PageAddress.file(at: address)?.path == pageFile.path
  }

}
