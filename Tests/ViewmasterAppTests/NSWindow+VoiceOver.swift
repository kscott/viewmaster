import AppKit

/// SwiftUI's text and buttons aren't AppKit views, so tests read and press them as VoiceOver does.
/// Only a running app answers it (`TestApp`).
extension NSWindow {

  // MARK: Internal

  /// Every piece of text VoiceOver would read in the window.
  var spokenTexts: [String] {
    spokenElements.flatMap(\.texts)
  }

  /// The text VoiceOver would read in one part of the window.
  func spokenTexts(in view: NSView) -> [String] {
    let place = convertToScreen(view.convert(view.bounds, to: nil))
    return spokenElements.filter { $0.middle.map(place.contains) == true }.flatMap(\.texts)
  }

  /// Presses the button with this label; false when there's none.
  func pressButton(_ label: String) -> Bool {
    let button = spokenElements.first {
      $0.text("AXRole") == "AXButton" && [$0.text("AXTitle"), $0.text("AXDescription")].contains(label)
    }

    return button?.press() ?? false
  }

  // MARK: Private

  private var spokenElements: [SpokenElement] {
    let id = accessibilityIdentifier().isEmpty ? UUID().uuidString : accessibilityIdentifier()
    setAccessibilityIdentifier(id)

    // macOS may list only the windows on the desktop he's looking at, and he can change desktops.
    collectionBehavior.formUnion([.canJoinAllSpaces, .fullScreenAuxiliary])

    // An app that has only just started may not answer yet, and macOS would wait six seconds for it.
    AXUIElementSetMessagingTimeout(AXUIElementCreateSystemWide(), 0.25)
    let app = SpokenElement(element: AXUIElementCreateApplication(getpid()))
    return app.elements("AXWindows").first { $0.text("AXIdentifier") == id }?.withDescendants ?? []
  }

}

// MARK: - SpokenElement

/// One thing VoiceOver can read or press. Within one process a request runs on the thread that asks,
/// so it has to be the main one.
@MainActor
private struct SpokenElement {

  // MARK: Internal

  let element: AXUIElement

  /// This and all that's in it, but not what's in a page: tests ask the page itself, and a long one is slow to go
  /// through.
  var withDescendants: [SpokenElement] {
    text("AXRole") == "AXWebArea" ? [self] : [self] + elements("AXChildren").flatMap(\.withDescendants)
  }

  var texts: [String] {
    [text("AXTitle"), text("AXDescription"), text("AXValue")].compactMap(\.self)
  }

  /// Its middle on the screen, measured from the bottom left as AppKit does; VoiceOver measures from the top.
  var middle: NSPoint? {
    var position = CGPoint.zero
    var size = CGSize.zero

    guard
      let top = NSScreen.screens.first?.frame.maxY,
      let positionValue = measure("AXPosition"),
      AXValueGetValue(positionValue, .cgPoint, &position),
      let sizeValue = measure("AXSize"),
      AXValueGetValue(sizeValue, .cgSize, &size)
    else {
      return nil
    }

    return NSPoint(x: position.x + size.width / 2, y: top - position.y - size.height / 2)
  }

  func text(_ attribute: String) -> String? {
    (value(attribute) as? String).flatMap { $0.isEmpty ? nil : $0 }
  }

  func elements(_ attribute: String) -> [SpokenElement] {
    (value(attribute) as? [AXUIElement] ?? []).map { SpokenElement(element: $0) }
  }

  func press() -> Bool {
    AXUIElementPerformAction(element, "AXPress" as CFString) == .success
  }

  // MARK: Private

  /// A position or a size.
  private func measure(_ attribute: String) -> AXValue? {
    value(attribute).flatMap { ([$0] as [AnyObject] as? [AXValue])?.first }
  }

  private func value(_ attribute: String) -> CFTypeRef? {
    var value: CFTypeRef?
    AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
    return value
  }

}
