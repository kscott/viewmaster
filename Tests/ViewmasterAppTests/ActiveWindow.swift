import AppKit

/// A window that says it's the one in use, as it would be for whoever clicks in it. A test's window
/// never is, since that would take the keyboard from what's on the screen.
final class ActiveWindow: NSWindow {
  override var isKeyWindow: Bool {
    true
  }

  override var isMainWindow: Bool {
    true
  }
}
