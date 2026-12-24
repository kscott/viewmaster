import ViewmasterCore
import WebKit

/// Calls `find.js` in the page (contracts/page-script.md). Calls reach the page in the order
/// they're made.
@MainActor
final class FindScript {

  // MARK: Internal

  /// What the page found: how many matches, the first at or below the top of the screen, and the
  /// one that's selected, if one is.
  struct Answer {

    // MARK: Lifecycle

    init?(_ value: Any?) {
      guard
        let found = value as? [String: Any],
        let count = found["count"] as? Int,
        let firstOnScreen = found["firstOnScreen"] as? Int
      else {
        return nil
      }

      self.count = count
      self.firstOnScreen = firstOnScreen
      selected = found["selected"] as? Int
    }

    // MARK: Internal

    let count: Int
    let firstOnScreen: Int
    let selected: Int?

  }

  /// The web view showing the page, while there is one.
  weak var page: WKWebView?

  /// `completion` gets nil when the page couldn't be searched.
  func search(_ pattern: FindPattern, marks: Bool, completion: @escaping @MainActor (Answer?) -> Void) {
    call(
      "return viewmasterFind.search(source, flags, marks)",
      arguments: ["source": pattern.source, "flags": pattern.flags, "marks": marks],
    ) {
      completion(Answer($0))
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

  // MARK: Private

  /// `completion` gets nil when the script failed, or gave nothing back.
  private func call(
    _ script: String,
    arguments: [String: Any] = [:],
    completion: @escaping @MainActor (Any?) -> Void = { _ in },
  ) {
    page?.callAsyncJavaScript(script, arguments: arguments, in: nil, in: .page) { result in
      completion(try? result.get())
    }
  }

}
