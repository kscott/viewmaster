import ViewmasterCore
import WebKit

// MARK: - ShownWebPage

/// A web page's answers, from `page.js`, `viewmaster.js` and `find.js` in it (contracts/page-script.md in specs
/// 004 and 006). Calls reach the page in the order they're made.
@MainActor
final class ShownWebPage: ShownPage {

  // MARK: Lifecycle

  init(_ webView: WKWebView) {
    self.webView = webView
  }

  // MARK: Internal

  /// The web view showing the page, while there is one.
  private(set) weak var webView: WKWebView?

  func position(completion: @escaping @MainActor (PagePosition?) -> Void) {
    call("return viewmaster.place()") {
      completion(PageOffset(reported: $0).map(PagePosition.scrolled))
    }
  }

  func start(at start: PageStart, showing size: TextSize, zoom: Zoom, completion: @escaping @MainActor () -> Void) {
    var argument = Self.argument(start)
    argument["showing"] = size.percent
    argument["zoom"] = zoom.argument

    call("viewmaster.start(start)", arguments: ["start": argument]) { _ in
      completion()
    }
  }

  func search(_ pattern: FindPattern, marks: Bool, completion: @escaping @MainActor (FindAnswer?) -> Void) {
    call(
      "return viewmasterFind.search(source, flags, marks)",
      arguments: ["source": pattern.source, "flags": pattern.flags, "marks": marks],
    ) {
      completion(FindAnswer(reported: $0))
    }
  }

  func show(_ match: Int, scrolls: Bool) {
    call("viewmasterFind.show(at, scrolls)", arguments: ["at": match, "scrolls": scrolls])
  }

  func select(_ match: Int) {
    call("viewmasterFind.select(at)", arguments: ["at": match])
  }

  func clear() {
    call("viewmasterFind.clear()")
  }

  func pageChanged() {
    call("viewmasterFind.pageChanged()")
  }

  func selectedText(completion: @escaping @MainActor (String) -> Void) {
    call("return viewmasterFind.selectedText()") {
      completion($0 as? String ?? "")
    }
  }

  func showSelection() {
    call("viewmasterFind.showSelection()")
  }

  func takeKeyboard() {
    webView?.window?.makeFirstResponder(webView)
  }

  // MARK: Private

  private static func argument(_ start: PageStart) -> [String: Any] {
    switch start {
    case .top,
         .place(.inPDF, _):
      [:]
    case .place(.scrolled(let offset), let size):
      ["down": offset.down, "across": offset.across, "size": size.percent]
    case .heading(let id):
      ["heading": id]
    }
  }

  private func call(
    _ script: String,
    arguments: [String: Any] = [:],
    completion: @escaping @MainActor (Any?) -> Void = { _ in },
  ) {
    webView?.call(script, arguments: arguments, completion: completion)
  }

}

extension FindAnswer {
  /// As `find.js` reports it; nil when that isn't an answer.
  init?(reported: Any?) {
    guard
      let found = reported as? [String: Any],
      let count = found["count"] as? Int,
      let firstOnScreen = found["firstOnScreen"] as? Int
    else {
      return nil
    }

    self.init(count: count, firstOnScreen: firstOnScreen, selected: found["selected"] as? Int)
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

extension Zoom {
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
