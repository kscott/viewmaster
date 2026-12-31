import AppKit
import Testing
import WebKit

/// Real clicks on what's in a page, which it can tell from a script's.
extension WKWebView {

  // MARK: Internal

  /// Clicks the first link or button with this text, scrolled to if it's off the screen.
  func click(_ text: String) async throws {
    let place = try await evaluateJavaScript("""
      (() => {
        const found = [...document.querySelectorAll("a, button, summary")].find((it) => it.textContent === "\(text)");
        found.scrollIntoViewIfNeeded();
        const box = found.getClientRects()[0];
        return [box.left + box.width / 2, box.top + box.height / 2];
      })()
      """)

    let middle = try #require(place as? [Double], "There's no “\(text)” to click.")
    let point = NSPoint(x: middle[0] * pageZoom, y: middle[1] * pageZoom + obscuredContentInsets.top)
    try mouseDown(with: mouse(.leftMouseDown, at: point))
    try mouseUp(with: mouse(.leftMouseUp, at: point))
  }

  // MARK: Private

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
