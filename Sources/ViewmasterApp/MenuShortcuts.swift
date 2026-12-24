import AppKit

/// Brings the menus up to date before a ⌘ shortcut is handled. SwiftUI hands a menu's items their
/// new state only when the menu opens, so a shortcut would go by what was dimmed the last time it
/// did: ⌘J with a word just selected only beeped (#71).
@MainActor
final class MenuShortcuts {

  // MARK: Internal

  func start() {
    monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
      if event.modifierFlags.contains(.command) {
        MainActor.assumeIsolated { NSApp.mainMenu.map(Self.update) }
      }

      return event
    }
  }

  // MARK: Private

  private var monitor: Any?

  /// Asks each menu's delegate, as AppKit does when the menu opens. Services isn't ours, and other
  /// apps fill it.
  private static func update(_ menu: NSMenu) {
    guard menu !== NSApp.servicesMenu else {
      return
    }

    menu.delegate?.menuNeedsUpdate?(menu)
    menu.items.compactMap(\.submenu).forEach(update)
  }

}
