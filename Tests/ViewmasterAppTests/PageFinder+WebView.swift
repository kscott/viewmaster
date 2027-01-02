import WebKit
@testable import ViewmasterApp

extension PageFinder {
  /// The web view showing the page; nil when something else draws it.
  var webView: WKWebView? {
    (page as? ShownWebPage)?.webView
  }
}
