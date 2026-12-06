import Foundation
import ViewmasterCore
import WebKit

/// Serves the page and every file it loads at its `PageAddress`, read by the app so files on any
/// volume load; WebKit's own file access stops at the boot volume's mount points (#27).
@MainActor
final class PageFileHandler: NSObject, WKURLSchemeHandler {

  // MARK: Internal

  func webView(_: WKWebView, start task: any WKURLSchemeTask) {
    guard let address = task.request.url, let file = PageAddress.file(at: address) else {
      task.didFailWithError(URLError(.unsupportedURL))
      return
    }

    let id = ObjectIdentifier(task)
    running.insert(id)

    // Off the main thread: an iCloud file that isn't downloaded yet downloads as it's read.
    Task {
      let result = await Task.detached { Result { try Data(contentsOf: file) } }.value
      guard running.remove(id) != nil else { return }

      switch result {
      case .success(let data):
        task.didReceive(URLResponse(
          url: address,
          mimeType: PageAddress.mimeType(of: file),
          expectedContentLength: data.count,
          textEncodingName: nil,
        ))

        task.didReceive(data)
        task.didFinish()

      case .failure(let error):
        task.didFailWithError(error)
      }
    }
  }

  /// WebKit no longer wants the file: it mustn't hear about it after this.
  func webView(_: WKWebView, stop task: any WKURLSchemeTask) {
    running.remove(ObjectIdentifier(task))
  }

  // MARK: Private

  private var running = Set<ObjectIdentifier>()

}
