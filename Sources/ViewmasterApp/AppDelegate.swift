import AppKit
import ViewmasterCore

/// Owns the folder windows: opens folders handed to the app or chosen, and quits after the last closes.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

  // MARK: Internal

  func applicationDidFinishLaunching(_: Notification) {
    if controllers.isEmpty {
      chooseFolders()
    }
  }

  func application(_: NSApplication, open urls: [URL]) {
    for url in urls {
      open(url)
    }
  }

  func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool {
    true
  }

  /// File > Open…: choose folders; cancelling with no window open leaves the empty window.
  func chooseFolders() {
    let panel = NSOpenPanel()
    panel.canChooseDirectories = true
    panel.canChooseFiles = false
    panel.allowsMultipleSelection = true
    panel.prompt = "Open"

    guard panel.runModal() == .OK else {
      if controllers.isEmpty {
        show(folder: nil)
      }

      return
    }

    for url in panel.urls {
      open(url)
    }
  }

  // MARK: Private

  private var controllers = [FolderWindowController]()

  /// Found once: in the app's Resources, or beside the executable under `swift run` (research R4).
  private lazy var theme = Result { () throws(PaneProblem) in
    try ThemeFiles(theme: .github, resources: Bundle.main.resourceURL ?? Bundle.main.bundleURL)
  }

  /// Fills the empty window if it's in front; otherwise opens a new one.
  private func open(_ folder: URL) {
    if let empty = controllers.first(where: { $0.isEmpty && $0.window?.isKeyWindow == true }) {
      empty.open(folder)
    } else {
      show(folder: folder)
    }
  }

  private func show(folder: URL?) {
    let model = FolderWindowModel(folder: folder, theme: theme)
    let controller = FolderWindowController(model: model) { [weak self] closed in
      self?.controllers.removeAll { $0 === closed }
    }

    controllers.append(controller)
    controller.showWindow(nil)
  }

}
