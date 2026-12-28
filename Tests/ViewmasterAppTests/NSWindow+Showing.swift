import AppKit

extension NSWindow {
  /// Puts a test's window on the screen, in front, without taking the keyboard from the app he's using.
  /// It's really there, on every Mac, so the page draws as it does for him (Ken, 2026-12-27).
  func showForTest() {
    orderFrontRegardless()
  }
}
