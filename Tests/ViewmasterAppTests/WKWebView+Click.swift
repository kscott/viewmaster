import AppKit
import Testing
import WebKit

/// Real clicks on what's in a page, which it can tell from a script's.
extension WKWebView {

  // MARK: Internal

  /// Clicks the first link or button with this text, scrolled to if it's off the screen.
  func click(_ text: String) async throws {
    try await click(in: Self.named(text))
  }

  /// Clicks the middle of a frame, on whatever the page in it has there.
  func clickFrame() async throws {
    try await click(in: "document.querySelector('iframe')")
  }

  /// Right-clicks the first link with this text. The page has to cancel the menu, or it shows and waits for him.
  func rightClick(_ text: String) async throws {
    let point = try await middle(of: Self.named(text))
    try rightMouseDown(with: mouse(.rightMouseDown, at: point))
    try rightMouseUp(with: mouse(.rightMouseUp, at: point))
  }

  // MARK: Private

  private static func named(_ text: String) -> String {
    "[...document.querySelectorAll('a, button, summary')].find((it) => it.textContent === \"\(text)\")"
  }

  private func click(in element: String) async throws {
    let point = try await middle(of: element)
    try mouseDown(with: mouse(.leftMouseDown, at: point))
    try mouseUp(with: mouse(.leftMouseUp, at: point))
  }

  private func middle(of element: String) async throws -> NSPoint {
    let place = try await evaluateJavaScript("""
      (() => {
        const found = \(element);
        found.scrollIntoViewIfNeeded();
        const box = found.getClientRects()[0];
        return [box.left + box.width / 2, box.top + box.height / 2];
      })()
      """)

    let middle = try #require(place as? [Double], "There's nothing to click.")
    return NSPoint(x: middle[0] * pageZoom, y: middle[1] * pageZoom + obscuredContentInsets.top)
  }

  private func mouse(_ type: NSEvent.EventType, at place: NSPoint) throws -> NSEvent {
    try #require(NSEvent.mouseEvent(
      with: type,
      location: convert(place, to: nil),
      modifierFlags: [],
      timestamp: ProcessInfo.processInfo.systemUptime,
      windowNumber: window?.windowNumber ?? 0,
      context: nil,
      eventNumber: 0,
      clickCount: 1,
      pressure: 1,
    ))
  }

}
