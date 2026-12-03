import AppKit
import SwiftUI

/// Hosts SwiftUI and acts on the click that brings its window forward, as Finder does, so a
/// sidebar click in a background window selects the row instead of only raising the window.
final class FirstClickHostingView<Content: View>: NSHostingView<Content> {
  override func acceptsFirstMouse(for _: NSEvent?) -> Bool {
    true
  }
}
