import AppKit
import Testing
@testable import ViewmasterApp

// MARK: - NSScreenPrintScaleSpec

@MainActor
struct NSScreenPrintScaleSpec {
  @Test
  func `a screen that can't say which display it is draws a PDF point for point`() {
    #expect(UnknownScreen().printScale == 1)
  }
}

// MARK: - UnknownScreen

private final class UnknownScreen: NSScreen {
  override var frame: NSRect {
    NSRect(x: 0, y: 0, width: 1920, height: 1080)
  }

  override var deviceDescription: [NSDeviceDescriptionKey: Any] {
    [:]
  }
}
