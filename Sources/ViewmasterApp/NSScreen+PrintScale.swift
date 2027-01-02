import AppKit
import ViewmasterCore

extension NSScreen {
  /// How large a PDF has to be drawn on this screen to be the size it would print.
  var printScale: Double {
    let number = deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID
    let millimeters = number.map(CGDisplayScreenSize)?.width ?? 0
    return PrintSize.scale(screenPoints: frame.width, screenMillimeters: millimeters)
  }
}
