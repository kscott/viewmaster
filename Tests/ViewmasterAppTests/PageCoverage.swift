import Foundation
import WebKit
@testable import ViewmasterApp

/// Saves which lines of the page's own scripts a test ran, when `scripts/coverage` asks for it by
/// naming a marked copy of the theme and a folder for the counts. Otherwise does nothing.
@MainActor
final class PageCoverage: NSObject, WKScriptMessageHandler {

  // MARK: Lifecycle

  private init(counts: URL) {
    self.counts = counts
  }

  // MARK: Internal

  /// The marked copy of the theme's folder.
  static let theme = folder(named: "VIEWMASTER_MARKED_THEME")

  /// Has each page the web view shows, from the one showing now, hand over its counts as it goes.
  static func follow(_ page: WKWebView) async throws {
    guard let counts = folder(named: "VIEWMASTER_PAGE_COUNTS") else {
      return
    }

    // Beside an HTML file the scripts are in a world of their own, and so are their counts.
    let world = page.scriptWorld
    let scripts = page.configuration.userContentController
    scripts.add(PageCoverage(counts: counts), contentWorld: world, name: message)

    scripts.addUserScript(
      WKUserScript(source: handOver, injectionTime: .atDocumentStart, forMainFrameOnly: true, in: world)
    )

    _ = try await page.callAsyncJavaScript(handOver, contentWorld: world)
  }

  /// Saves the last page's counts before its window closes. Runs the run loop until the page answers,
  /// since a window on its way out can't wait any other way.
  static func save(from page: WKWebView?) {
    guard let page, let counts = folder(named: "VIEWMASTER_PAGE_COUNTS") else {
      return
    }

    var isAnswered = false

    page.call("return \(read)") { answer in
      isAnswered = true
      save(answer, in: counts)
    }

    let limit = Date(timeIntervalSinceNow: 5)

    while !isAnswered, limit.timeIntervalSinceNow > 0 {
      RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
    }
  }

  func userContentController(_: WKUserContentController, didReceive message: WKScriptMessage) {
    Self.save(message.body, in: counts)
  }

  // MARK: Private

  private static let message = "pageCounts"
  private static let read = "JSON.stringify(self.__coverage__ || {})"

  /// The marked worker's answers carry its own counts (`scripts/page-coverage/instrument.mjs`).
  private static let handOver = """
    window.addEventListener("pagehide", () => window.webkit.messageHandlers.\(message).postMessage(\(read)));
    window.Worker = class extends window.Worker {
      constructor(address) {
        super(address);
        this.addEventListener("message", (event) => Object.assign(self.__coverage__, event.data.counts));
      }
    }
    """

  private let counts: URL

  private static func folder(named variable: String) -> URL? {
    ProcessInfo.processInfo.environment[variable].map { URL(filePath: $0, directoryHint: .isDirectory) }
  }

  private static func save(_ answer: Any?, in counts: URL) {
    if let text = answer as? String {
      try? Data(text.utf8).write(to: counts.appending(path: "\(UUID().uuidString).json"))
    }
  }

}
