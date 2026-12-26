import ViewmasterCore
import WebKit

// MARK: - PageScript

/// Calls `viewmaster.js` in the page for the navigator: where the page is, and where it starts
/// (specs/006-note-links/contracts/page-script.md).
@MainActor
final class PageScript {

  // MARK: Internal

  /// The web view showing the page, while there is one.
  weak var page: WKWebView?

  /// How far down the page is now; nil when it can't say.
  func place(completion: @escaping @MainActor (Double?) -> Void) {
    page?.call("return viewmaster.place()") {
      completion($0 as? Double)
    }
  }

  /// Moves the page to `start`, its text ending up at `size`.
  func start(at start: PageStart, showing size: TextSize, completion: @escaping @MainActor () -> Void = { }) {
    page?.call("viewmaster.start(start)", arguments: ["start": Self.argument(start, showing: size)]) { _ in
      completion()
    }
  }

  // MARK: Private

  private static func argument(_ start: PageStart, showing size: TextSize) -> [String: Any] {
    switch start {
    case .top:
      ["showing": size.percent]
    case .place(let offset, let placeSize):
      ["showing": size.percent, "offset": offset, "size": placeSize.percent]
    case .heading(let id):
      ["showing": size.percent, "heading": id]
    }
  }

}

extension WKWebView {
  /// Runs `script` in the page, after any called before it. `completion` gets nil when it failed, or
  /// gave nothing back.
  func call(
    _ script: String,
    arguments: [String: Any] = [:],
    completion: @escaping @MainActor (Any?) -> Void = { _ in },
  ) {
    callAsyncJavaScript(script, arguments: arguments, in: nil, in: .page) { result in
      completion(try? result.get())
    }
  }
}
