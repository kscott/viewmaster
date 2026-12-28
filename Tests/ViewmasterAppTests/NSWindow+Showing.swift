import AppKit

extension NSWindow {
  /// Puts a test's window on the screen, in front, without taking the keyboard from the app he's using.
  /// It's really there, on every Mac, so the page draws as it does for him (Ken, 2026-12-27). His own
  /// clicks and scrolling go through it to the window underneath; a test's clicks don't come from the mouse.
  func showForTest() {
    ignoresMouseEvents = true
    orderFrontRegardless()
  }
}
