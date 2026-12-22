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

  static func dismantleNSView(_: WKWebView, coordinator: PageCoordinator) {
    coordinator.removePageFile()
  }

  func makeCoordinator() -> PageCoordinator {
    PageCoordinator()
  }

  func makeNSView(context: Context) -> WKWebView {
    let configuration = WKWebViewConfiguration()
    configuration.setURLSchemeHandler(context.coordinator.files, forURLScheme: PageAddress.scheme)

    let webView = WKWebView(frame: .zero, configuration: configuration)
    webView.navigationDelegate = context.coordinator

    // A new web view backs itself in white and can show it before the first page draws, so it's
    // hidden until the first page finishes. Its backing color stays WebKit's own, the page's,
    // because that's what shows through the title bar (research R10).
    webView.isHidden = true
    return webView
  }

  func updateNSView(_ webView: WKWebView, context: Context) {
    context.coordinator.show(page, documentID: documentID, in: webView)
  }
}

// MARK: - PageCoordinator

/// Loads pages from the app's Caches folder (never the viewed folder) and follows LinkPolicy.
@MainActor
final class PageCoordinator: NSObject, WKNavigationDelegate {

  // MARK: Internal

  /// Serves the page and its files to the web view (`PageAddress`).
  let files = PageFileHandler()

  func show(_ page: RenderedPage, documentID: String, in webView: WKWebView) {
    defer { shown = (documentID, page) }

    guard let shown, shown.documentID == documentID else {
      load(page, in: webView)
      return
    }

    guard shown.page.fragment != page.fragment else {
      return
    }

    update(page, in: webView)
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

  func webView(_ webView: WKWebView, didFinish _: WKNavigation?) {
    webView.isHidden = false
  }

  func webView(_ webView: WKWebView, didFail _: WKNavigation?, withError _: any Error) {
    webView.isHidden = false
  }

  // MARK: Private

  private var shown: (documentID: String, page: RenderedPage)?

  private let pageFile = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask)[0]
    .appendingPathComponent(Bundle.main.bundleIdentifier ?? "com.kenscott.viewmaster", isDirectory: true)
    .appendingPathComponent("page-\(UUID().uuidString).html")

  private static func failurePage(_ error: any Error) -> String {
    "<p>Viewmaster couldn’t prepare the page: \(error.localizedDescription)</p>"
  }

  private func load(_ page: RenderedPage, in webView: WKWebView) {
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
      guard error != nil, let self, let webView else { return }
      load(page, in: webView)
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
