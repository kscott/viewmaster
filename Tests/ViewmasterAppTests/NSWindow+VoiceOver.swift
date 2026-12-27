import AppKit

/// SwiftUI's text and buttons aren't AppKit views, so tests read and press them as VoiceOver does.
/// Only a running app answers it (`TestApp`).
extension NSWindow {

  // MARK: Internal

  /// Every piece of text VoiceOver would read in the window.
  var spokenTexts: [String] {
    spokenElements.flatMap { [$0.text("AXTitle"), $0.text("AXDescription"), $0.text("AXValue")].compactMap(\.self) }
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

  var withDescendants: [SpokenElement] {
    [self] + elements("AXChildren").flatMap(\.withDescendants)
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

  private func value(_ attribute: String) -> CFTypeRef? {
    var value: CFTypeRef?
    AXUIElementCopyAttributeValue(element, attribute as CFString, &value)
    return value
  }

}
