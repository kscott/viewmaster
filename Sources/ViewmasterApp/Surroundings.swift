import AppKit
import ViewmasterCore

// MARK: - HandedOver

/// SwiftUI makes the app delegate itself, so a test that starts the whole app hands over its
/// surroundings here; nil otherwise. Not in `Surroundings`: a type on the main actor can't hold a
/// task-local for every compiler we build with.
enum HandedOver {
  @TaskLocal static var surroundings: Surroundings?
}

// MARK: - Surroundings

/// What the app shares with the rest of the Mac: its settings, the recent list, the search text, its
/// own files, and putting things on screen. Tests put their own in its place, so they never touch his.
@MainActor
struct Surroundings {
  var defaults = UserDefaults.standard
  var recentFolders = RecentFolders()
  var findPasteboard = FindPasteboard()
  var updates = Updates()

  /// Finds the theme: in the app's Resources, or beside the executable under `swift run` (research R4).
  var theme: () -> Result<ThemeFiles, PaneProblem> = {
    Result { () throws(PaneProblem) in
      try ThemeFiles(theme: .github, resources: Bundle.main.resourceURL ?? Bundle.main.bundleURL)
    }
  }

  /// Shows an Open dialog and gives back what was chosen; nothing when it's cancelled.
  var ask: (NSOpenPanel, @escaping @MainActor ([URL]) -> Void) -> Void = { panel, didAnswer in
    panel.begin { response in
      MainActor.assumeIsolated { didAnswer(response == .OK ? panel.urls : []) }
    }
  }

  /// Shows an alert until it's answered.
  var warn: (NSAlert) -> Void = { $0.runModal() }

  /// Runs the app menu's own Settings… item (⌘,): SwiftUI's Settings window doesn't answer
  /// AppKit's `showSettingsWindow:` on current macOS.
  var openSettings: () -> Void = {
    guard
      let appMenu = NSApp.mainMenu?.items.first?.submenu,
      let index = appMenu.items.firstIndex(where: { $0.keyEquivalent == "," && $0.keyEquivalentModifierMask == .command })
    else {
      return
    }

    NSApp.activate()
    appMenu.performActionForItem(at: index)
  }

  /// Whether a window is the one he's using.
  var isInFront: (NSWindow) -> Bool = \.isKeyWindow

  /// Puts a window on screen, in front.
  var show: (NSWindowController) -> Void = { $0.showWindow(nil) }
}
