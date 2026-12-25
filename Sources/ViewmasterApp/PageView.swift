import AppKit
import SwiftUI
import ViewmasterCore
import WebKit

// MARK: - PageView

/// Shows a rendered page in a web view; the same document updates in place to keep its scroll.
struct PageView: NSViewRepresentable {
  /// The page to show.
  let page: RenderedPage

  /// Which file the page is; a change of ID loads a fresh page, the same ID updates in place.
  let documentID: String

  /// How far down a fresh page starts; nil for its top. An update in place keeps its scroll.
  let startingOffset: Double?

  /// How big the page's text is.
  let textSize: TextSize

  /// Told how far down the page is once scrolling stops or its text changes size, and which
  /// document's page it was.
  let didScroll: (_ offset: Double, _ documentID: String) -> Void

  /// Looks in the page; told when it loads, changes, or has something selected.
  let finder: PageFinder

  static func dismantleNSView(_: WKWebView, coordinator: PageCoordinator) {
    coordinator.removePageFile()
  }

  func makeCoordinator() -> PageCoordinator {
    PageCoordinator(finder: finder)
  }

  func makeNSView(context: Context) -> WKWebView {
    let configuration = WKWebViewConfiguration()
    configuration.setURLSchemeHandler(context.coordinator.files, forURLScheme: PageAddress.scheme)
    configuration.userContentController.add(context.coordinator, name: PageCoordinator.scrollMessage)
    configuration.userContentController.add(context.coordinator, name: PageCoordinator.selectionMessage)

    let webView = WKWebView(frame: .zero, configuration: configuration)
    webView.navigationDelegate = context.coordinator
    finder.script.page = webView

    // A new web view backs itself in white and can show it before the first page draws, so it's
    // hidden until the first page finishes. Its backing color stays WebKit's own, the page's,
    // because that's what shows through the title bar (research R10).
    webView.isHidden = true
    return webView
  }

  func updateNSView(_ webView: WKWebView, context: Context) {
    context.coordinator.didScroll = didScroll
    context.coordinator.show(page, documentID: documentID, startingAt: startingOffset, in: webView)
    context.coordinator.resizeText(to: textSize, in: webView)
  }
}

// MARK: - PageCoordinator

/// Loads pages from the app's Caches folder (never the viewed folder), follows LinkPolicy, and
/// passes on what the page reports: scrolling, selecting, and to Find that it loaded or changed.
@MainActor
final class PageCoordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {

  // MARK: Lifecycle

  init(finder: PageFinder) {
    self.finder = finder
  }

  // MARK: Internal

  /// The message `viewmaster.js` posts once scrolling stops.
  static let scrollMessage = "viewmasterScroll"

  /// The message `find.js` posts when something is selected on the page, or no longer is.
  static let selectionMessage = "viewmasterSelection"

  /// Serves the page and its files to the web view (`PageAddress`).
  let files = PageFileHandler()

  var didScroll: ((_ offset: Double, _ documentID: String) -> Void)?

  func show(_ page: RenderedPage, documentID: String, startingAt offset: Double?, in webView: WKWebView) {
    defer { shown = (documentID, page) }

    guard let shown, shown.documentID == documentID else {
      startingOffset = offset
      load(page, in: webView)
      return
    }

    guard shown.page.fragment != page.fragment else {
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

    guard let loadedID, loadedID == shown?.documentID else {
      return
    }

    webView.evaluateJavaScript(resizeScript) { [weak self] offset, _ in
      if let offset = offset as? Double {
        self?.didScroll?(offset, loadedID)
      }
    }
  }

  func removePageFile() {
    try? FileManager.default.removeItem(at: pageFile)
  }

  func webView(
    _: WKWebView,
    decidePolicyFor action: WKNavigationAction,
    decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void,
  ) {
    guard action.navigationType == .linkActivated, let link = action.request.url, let shown else {
      decisionHandler(.allow)
      return
    }

    decisionHandler(.cancel)
    follow(link, policy: LinkPolicy(link: link, folder: shown.page.folder), in: action.targetFrame?.webView)
  }

  /// From here on, reports come from the new page; until now they were the old one's.
  func webView(_: WKWebView, didCommit _: WKNavigation?) {
    reportingID = shown?.documentID
  }

  /// Sizes the text, then scrolls to where the page starts, before showing it, so it isn't seen to
  /// jump. In that order: the place was remembered at that size.
  func webView(_ webView: WKWebView, didFinish _: WKNavigation?) {
    loadedID = reportingID
    finder.didLoadPage()

    let scripts = [
      textSize.isNormal ? nil : resizeScript,
      startingOffset.map { "window.scrollTo(0, \($0))" },
    ].compactMap(\.self)

    startingOffset = nil

    guard !scripts.isEmpty else {
      webView.isHidden = false
      return
    }

    webView.evaluateJavaScript(scripts.joined(separator: ";")) { [weak webView] _, _ in
      webView?.isHidden = false
    }
  }

  func userContentController(_: WKUserContentController, didReceive message: WKScriptMessage) {
    if message.name == Self.selectionMessage {
      finder.didChangeSelection((message.body as? [String: Bool])?["isSelected"] ?? false)
      return
    }

    guard let reportingID, let report = message.body as? [String: Double], let offset = report["offset"] else {
      return
    }

    didScroll?(offset, reportingID)
  }

  func webView(_ webView: WKWebView, didFail _: WKNavigation?, withError _: any Error) {
    webView.isHidden = false
  }

  // MARK: Private

  private let finder: PageFinder

  private var shown: (documentID: String, page: RenderedPage)?

  /// Where the page now loading starts, until it has.
  private var startingOffset: Double?

  /// The document whose page is in the web view; behind `shown` while a new one loads.
  private var reportingID: String?

  /// The document whose page has finished loading; nil while one loads.
  private var loadedID: String?

  private var textSize = TextSize.normal

  private let pageFile = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
    .appendingPathComponent(Bundle.main.bundleIdentifier ?? "com.kenscott.viewmaster", isDirectory: true)
    .appendingPathComponent("page-\(UUID().uuidString).html")

  private var resizeScript: String {
    "viewmaster.setTextSize(\(textSize.percent))"
  }

  private static func failurePage(_ error: any Error) -> String {
    "<p>Viewmaster couldn’t prepare the page: \(error.localizedDescription)</p>"
  }

  private func load(_ page: RenderedPage, in webView: WKWebView) {
    loadedID = nil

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

  private func follow(_ link: URL, policy: LinkPolicy, in webView: WKWebView?) {
    switch policy {
    case .scroll(let id):
      let argument = (try? String(data: JSONEncoder().encode(id), encoding: .utf8)) ?? "\"\""
      webView?.evaluateJavaScript("document.getElementById(\(argument))?.scrollIntoView()")

    case .openExternally:
      NSWorkspace.shared.open(link)

    case .ignore:
      break
    }
  }

}
