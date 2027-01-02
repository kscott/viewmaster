import AppKit
import SwiftUI
import ViewmasterCore
import WebKit

/// Shows a page in a web view; the same document updates in place to keep its scroll.
struct PageView: NSViewRepresentable {
  /// The page to show. Another ID loads a fresh page; the same one updates in place.
  let page: RenderedPage

  /// Whether the page is what he chose last; until the next one is ready, it isn't, and the text size
  /// is already the next one's.
  let isCurrent: Bool

  /// How big the page's text is.
  let textSize: TextSize

  /// How large the page's picture is drawn.
  let zoom: Zoom

  /// How far an HTML page is zoomed.
  let pageZoom: TextSize

  /// How much of the web view the title bar and the status bar cover: the page starts below one and
  /// ends above the other. WebKit works that out by itself only for the title bar.
  let covered: EdgeInsets

  /// Told where the page is once scrolling stops or its text or picture changes size, and which
  /// document's page it was.
  let didScroll: (_ position: PagePosition, _ documentID: PageID) -> Void

  /// Looks in the page; told when it loads, changes, or has something selected.
  let finder: PageFinder

  /// Follows the page's links, and moves a fresh page to where it starts.
  let navigator: PageNavigator

  static func dismantleNSView(_ webView: WKWebView, coordinator: PageCoordinator) {
    coordinator.close(webView)
  }

  func makeCoordinator() -> PageCoordinator {
    PageCoordinator(finder: finder, navigator: navigator)
  }

  func makeNSView(context: Context) -> WKWebView {
    let webView = WebViewSetup.webView(for: page, coordinator: context.coordinator)
    let shownPage = ShownWebPage(webView)
    finder.page = shownPage
    navigator.page = shownPage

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

    guard isCurrent else {
      return
    }

    context.coordinator.resizeText(to: textSize, in: webView)
    context.coordinator.zoomPicture(to: zoom, in: webView)

    // WebKit's own zoom takes in everything on the page, and keeps the place (spec 011, research).
    if page.drawing == .webFile {
      webView.pageZoom = Double(pageZoom.percent) / 100
    }
  }
}
