import ViewmasterCore
import WebKit

// MARK: - PageScript

/// Calls `page.js` and `viewmaster.js` in the page for the navigator: where the page is, and where it starts
/// (specs/006-note-links/contracts/page-script.md).
@MainActor
final class PageScript {

  // MARK: Internal

  /// The web view showing the page, while there is one.
  weak var page: WKWebView?

  /// Where the page is now; nil when it can't say.
  func place(completion: @escaping @MainActor (PageOffset?) -> Void) {
    page?.call("return viewmaster.place()") {
      completion(PageOffset(reported: $0))
    }
  }

  /// Moves the page to `start`, its text ending up at `size`, or its picture at `zoom`.
  func start(
    at start: PageStart,
    showing size: TextSize,
    zoom: PictureZoom,
    completion: @escaping @MainActor () -> Void = { },
  ) {
    var argument = Self.argument(start)
    argument["showing"] = size.percent
    argument["zoom"] = zoom.argument

    page?.call("viewmaster.start(start)", arguments: ["start": argument]) { _ in
      completion()
    }
  }

  // MARK: Private

  private static func argument(_ start: PageStart) -> [String: Any] {
    switch start {
    case .top:
      [:]
    case .place(let offset, let size):
      ["down": offset.down, "across": offset.across, "size": size.percent]
    case .heading(let id):
      ["heading": id]
    }
  }

}

extension PageOffset {
  /// As the page's scripts report it; nil when that isn't a place.
  init?(reported: Any?) {
    guard let place = reported as? [String: Any], let down = place["down"] as? Double else {
      return nil
    }

    self.init(down: down, across: place["across"] as? Double ?? 0)
  }
}

extension PictureZoom {
  /// As the page's scripts take it: a word, or a percentage.
  var argument: Any {
    switch self {
    case .automatic: "automatic"
    case .fit: "fit"
    case .percent(let percent): percent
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
    callAsyncJavaScript(script, arguments: arguments, in: nil, in: scriptWorld) { result in
      completion(try? result.get())
    }
  }
}
