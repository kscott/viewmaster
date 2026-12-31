import Foundation
import ViewmasterCore
import WebKit

// MARK: - PageMessage

/// What the page's scripts post to the app.
enum PageMessage: String, CaseIterable {
  /// Scrolling stopped.
  case scroll = "viewmasterScroll"

  /// Something is selected on the page, or no longer is.
  case selection = "viewmasterSelection"

  /// The pointer is on a link, or no longer is.
  case link = "viewmasterLink"

  /// A `file:` link was clicked, which WebKit can drop without asking.
  case fileLink = "viewmasterFileLink"

  /// He clicked or pressed a key in the page, or opened a menu on a link.
  case action = "viewmasterAction"

  /// Coloring a long file started, or is over.
  case coloring = "viewmasterColoring"

  /// The picture was drawn at another size.
  case picture = "viewmasterPicture"

  /// An HTML file's own content is in, so it can be seen.
  case ready = "viewmasterReady"

  /// An HTML file changed its own text while Find has matches in it.
  case change = "viewmasterChange"
}

// MARK: - PageCoordinator + WKScriptMessageHandler

/// Passes on what the page reports: scrolling, selecting, the link pointed at, what he clicks.
extension PageCoordinator: WKScriptMessageHandler {

  // MARK: Internal

  func userContentController(_: WKUserContentController, didReceive message: WKScriptMessage) {
    let body = message.body as? [String: Any]
    let link = (body?["href"] as? String).flatMap(URL.init(string:))

    // A click in a frame can lead somewhere; nothing else in one is the page's.
    if message.name == PageMessage.action.rawValue {
      let place = message.frameInfo.isMainFrame ? PageOffset(reported: body?["place"]) : nil
      lastAction = PageAction(at: .now, menuOn: link, from: place)
    } else if message.frameInfo.isMainFrame, let name = PageMessage(rawValue: message.name) {
      didReport(name, body, link: link, from: message.webView)
    }
  }

  // MARK: Private

  private func didReport(_ message: PageMessage, _ body: [String: Any]?, link: URL?, from webView: WKWebView?) {
    switch message {
    case .scroll:
      report(body, from: reportingID)

    case .selection:
      finder.didChangeSelection(body?["isSelected"] as? Bool ?? false)

    case .link:
      navigator.didPoint(at: link)

    case .fileLink:
      link.map(follow)

    case .coloring:
      didChangeColoring(isBusy: body?["isBusy"] as? Bool ?? false)

    case .picture:
      if let reportingID, let percent = body?["percent"] as? Double {
        navigator.window?.didDrawPicture(at: percent, in: reportingID)
      }

    case .ready:
      webView.map(didLoad)

    case .change:
      finder.didUpdatePage()

    case .action:
      break
    }
  }

  private func didChangeColoring(isBusy: Bool) {
    navigator.window?.loader.didChangeColoring(isBusy: isBusy)

    // The colors replaced the text Find was looking in.
    if !isBusy {
      finder.didUpdatePage()
    }
  }

}
