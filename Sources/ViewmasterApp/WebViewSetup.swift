import ViewmasterCore
import WebKit

// MARK: - WebViewSetup

/// Makes the web view each kind of page gets: one for the pages Viewmaster writes, which load through the app
/// (`PageAddress`), and one for an HTML file, which loads as it does in a browser and is closed off from the
/// app (spec 011, FR-004, FR-005).
@MainActor
enum WebViewSetup {

  // MARK: Internal

  static func webView(for page: RenderedPage, coordinator: PageCoordinator) -> PageWebView {
    let configuration = WKWebViewConfiguration()
    let world: WKContentWorld

    switch page.contents {
    // A PDF never gets here: `PDFPageView` draws it.
    case .built,
         .pdf:
      world = .page
      configuration.setURLSchemeHandler(coordinator.files, forURLScheme: PageAddress.scheme)

    case .file(_, let script):
      world = .viewmaster
      configuration.websiteDataStore = savedByPages
      configuration.preferences.javaScriptCanOpenWindowsAutomatically = false

      configuration.userContentController.addUserScript(
        WKUserScript(source: script, injectionTime: .atDocumentStart, forMainFrameOnly: false, in: world)
      )
    }

    for message in PageMessage.allCases {
      configuration.userContentController.add(coordinator, contentWorld: world, name: message.rawValue)
    }

    let webView = PageWebView(frame: .zero, configuration: configuration)
    webView.world = world
    webView.navigationDelegate = coordinator
    webView.uiDelegate = coordinator.dialogs
    return webView
  }

  // MARK: Private

  /// What HTML pages save for themselves, such as a remembered tab: shared by them as in a browser, in
  /// memory only, and gone when Viewmaster quits.
  private static let savedByPages = WKWebsiteDataStore.nonPersistent()

}

// MARK: - PageWebView

/// A web view that knows which script world Viewmaster's own scripts are in.
final class PageWebView: WKWebView {
  fileprivate(set) var world = WKContentWorld.page
}

extension WKContentWorld {
  /// Where Viewmaster's scripts run beside an HTML file's: they share the page, but see nothing of each
  /// other's.
  static let viewmaster = WKContentWorld.world(name: "Viewmaster")
}

extension WKWebView {
  /// The world Viewmaster's scripts are in.
  var scriptWorld: WKContentWorld {
    (self as? PageWebView)?.world ?? .page
  }
}
