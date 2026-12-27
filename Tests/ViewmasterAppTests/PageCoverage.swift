import Foundation
import WebKit

/// Saves which lines of the page's own scripts a test ran, when `scripts/coverage` asks for it by
/// naming a marked copy of the theme and a folder for the counts. Otherwise does nothing.
@MainActor
enum PageCoverage {

  // MARK: Internal

  /// The marked copy of the theme's folder.
  static let theme = folder(named: "VIEWMASTER_MARKED_THEME")

  /// Reads the page's counts, which go when it does: before it shows another, and before it closes.
  /// Runs the run loop until the page answers, so a window can wait for it on its way out.
  static func save(from page: WKWebView?) {
    guard let page, let counts = folder(named: "VIEWMASTER_PAGE_COUNTS") else {
      return
    }

    var isAnswered = false

    page.evaluateJavaScript("JSON.stringify(self.__coverage__ || {})") { answer, _ in
      isAnswered = true

      if let text = answer as? String {
        try? Data(text.utf8).write(to: counts.appending(path: "\(UUID().uuidString).json"))
      }
    }

    let limit = Date(timeIntervalSinceNow: 5)

    while !isAnswered, limit.timeIntervalSinceNow > 0 {
      RunLoop.main.run(mode: .default, before: Date(timeIntervalSinceNow: 0.01))
    }
  }

  // MARK: Private

  private static func folder(named variable: String) -> URL? {
    ProcessInfo.processInfo.environment[variable].map { URL(filePath: $0, directoryHint: .isDirectory) }
  }

}
