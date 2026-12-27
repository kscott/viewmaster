import AppKit
import ViewmasterCore

// MARK: - AppDelegate

/// Owns the folder windows: decides at launch what opens, opens folders handed in or chosen,
/// remembers the open windows for next time, and quits after the last closes (research R8).
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {

  // MARK: Internal

  let recentFolders = RecentFolders()
  let frontWindow = FrontFolderWindow()
  let updates = Updates()

  /// One folder per window, never tabs (#36): this takes AppKit's tab items out of the menus. Set
  /// before the first window, which would otherwise already allow them.
  func applicationWillFinishLaunching(_: Notification) {
    NSWindow.allowsAutomaticWindowTabbing = false
  }

  func applicationDidFinishLaunching(_: Notification) {
    updates.start(info: Bundle.main.infoDictionary ?? [:])
    followFrontWindow()
    menuShortcuts.start()

    let plan = LaunchPlan(
      handedIn: (handedIn ?? []).map { OpenRequest.window(for: $0, reader: reader) },
      previouslyOpen: OpenFolders(stored: defaults.data(forKey: Self.openFoldersKey)),
      defaultFolder: defaultFolder,
      defaultFolderExists: defaultFolder.map(isFolder) ?? false,
    )

    handedIn = nil
    carryOut(plan)
  }

  /// Finder, a Dock drop and `open -a`. Before launch finishes these wait for `LaunchPlan`.
  func application(_: NSApplication, open urls: [URL]) {
    guard handedIn == nil else {
      handedIn?.append(contentsOf: urls)
      return
    }

    let inFront = controllers.first { $0.window?.isKeyWindow == true }

    for url in urls {
      open(OpenRequest.window(for: url, reader: reader), from: inFront)
    }
  }

  /// Not while an Open dialog waits for its answer: at first launch it's the only window, and AppKit
  /// asks as it closes, before the chosen folder's window opens (#86).
  func applicationShouldTerminateAfterLastWindowClosed(_: NSApplication) -> Bool {
    openDialogCount == 0
  }

  /// ⌘Q leaves the stored windows as they are, so they come back next launch.
  func applicationWillTerminate(_: Notification) {
    isTerminating = true
  }

  /// File > Open…: choose folders or notes in a modeless panel, as Preview and TextEdit do, so the
  /// other windows stay usable; what can't be shown is dimmed (#37). Cancelling with no window open
  /// leaves the empty window. Launch passes a `message`, since there the dialog is all that shows and
  /// nothing else names the app (#85).
  func showOpenDialog(message: String = "") {
    let inFront = controllers.first { $0.window?.isKeyWindow == true }
    let panel = NSOpenPanel()
    panel.canChooseDirectories = true
    panel.canChooseFiles = true
    panel.delegate = self
    panel.allowsMultipleSelection = true
    panel.prompt = "Open"
    panel.message = message

    panel.directoryURL = OpenDialogStart.folder(
      defaultFolder: defaultFolder,
      defaultFolderExists: defaultFolder.map(isFolder) ?? false,
      home: FileManager.default.homeDirectoryForCurrentUser,
    )

    openDialogCount += 1

    panel.begin { [weak self] response in
      MainActor.assumeIsolated {
        self?.didChoose(response == .OK ? panel.urls : [], from: inFront)
        self?.openDialogCount -= 1
      }
    }
  }

  /// Fills the empty window if it's in front; otherwise opens a new one.
  func open(_ folder: URL) {
    let window = OpenFolders.Window(folder: folder, state: WindowState())
    open(window, from: controllers.first { $0.window?.isKeyWindow == true })
  }

  // MARK: Private

  private static let openFoldersKey = "openFolders"

  private let defaults = UserDefaults.standard
  private let findPasteboard = FindPasteboard()
  private let menuShortcuts = MenuShortcuts()
  private let reader = FolderReader()
  private var controllers = [FolderWindowController]()

  /// Folders and files handed in while launching; nil once launch has finished.
  private var handedIn: [URL]? = []

  private var isTerminating = false

  /// Open dialogs still waiting for an answer.
  private var openDialogCount = 0

  /// Found once: in the app's Resources, or beside the executable under `swift run` (research R4).
  private lazy var theme = Result { () throws(PaneProblem) in
    try ThemeFiles(theme: .github, resources: Bundle.main.resourceURL ?? Bundle.main.bundleURL)
  }

  /// The default folder from Settings; Settings stores an empty path for none.
  private var defaultFolder: URL? {
    defaults.string(forKey: SettingsView.defaultFolderKey)
      .flatMap { $0.isEmpty ? nil : URL(fileURLWithPath: $0, isDirectory: true) }
  }

  /// The folder windows, front to back, then any that aren't on screen.
  private var controllersInOrder: [FolderWindowController] {
    let onScreen = NSApp.orderedWindows.compactMap { window in controllers.first { $0.window === window } }
    return onScreen + controllers.filter { controller in !onScreen.contains { $0 === controller } }
  }

  private func didChoose(_ urls: [URL], from inFront: FolderWindowController?) {
    let windows = urls.compactMap { OpenDialogChoice.window(for: $0, reader: reader) }

    if windows.isEmpty, controllers.isEmpty {
      show(folder: nil)
    }

    for window in windows {
      open(window, from: inFront)
    }
  }

  /// Shows a file in the window already open on its project or folder, if there is one (#106, #113).
  private func open(_ window: OpenFolders.Window, start: PageStart = .top, from inFront: FolderWindowController?) {
    let open = controllersInOrder.filter { !$0.isEmpty }

    switch OpenRequest(window, openFolders: open.compactMap(\.model.folder)) {
    case .show(let item, let index):
      open[index].show(item, start: start)
      recentFolders.note(window.folder)

    case .newWindow(let new):
      openNew(new, start: start, from: inFront)
    }
  }

  /// `inFront` is the window in front when the open was asked for; an empty one is filled once.
  private func openNew(_ window: OpenFolders.Window, start: PageStart, from inFront: FolderWindowController?) {
    if let empty = inFront, empty.isEmpty, controllers.contains(where: { $0 === empty }) {
      empty.open(window)
      recentFolders.note(window.folder)
    } else {
      show(folder: window.folder, state: window.state, start: start)
    }
  }

  private func carryOut(_ plan: LaunchPlan) {
    switch plan {
    case .open(let windows):
      for window in windows {
        show(folder: window.folder, state: window.state)
      }

    case .reportMissingDefault(let folder):
      show(folder: nil)
      reportMissing(defaultFolder: folder)

    case .askForFolder:
      showOpenDialog(message: "Choose a folder to view in Viewmaster.")
    }
  }

  /// Names the missing default folder, then opens Settings to choose another (FR-004a).
  private func reportMissing(defaultFolder folder: URL) {
    let alert = NSAlert()
    alert.messageText = "The default folder “\(folder.lastPathComponent)” is missing."

    // HIG Alerts: the button names its result; the text stays short (Ken, 2026-12-05).
    alert.informativeText = "Choose another."
    alert.addButton(withTitle: "Open Settings")
    alert.runModal()
    openSettings()
  }

  /// Runs the app menu's own Settings… item (⌘,): SwiftUI's Settings window doesn't answer
  /// AppKit's `showSettingsWindow:` on current macOS.
  private func openSettings() {
    guard
      let appMenu = NSApp.mainMenu?.items.first?.submenu,
      let index = appMenu.items.firstIndex(where: { $0.keyEquivalent == "," && $0.keyEquivalentModifierMask == .command })
    else {
      return
    }

    NSApp.activate()
    appMenu.performActionForItem(at: index)
  }

  /// Keeps `frontWindow` on the folder window that's main, so the View menu acts on and titles
  /// itself from that window, even while Settings is the key window.
  private func followFrontWindow() {
    NotificationCenter.default.addObserver(
      forName: NSWindow.didBecomeMainNotification,
      object: nil,
      queue: .main,
    ) { [weak self] note in
      let window = note.object as? NSWindow
      MainActor.assumeIsolated { self?.didBecomeMain(window) }
    }
  }

  private func didBecomeMain(_ window: NSWindow?) {
    if let controller = controllers.first(where: { $0.window === window }) {
      frontWindow.model = controller.model
    }
  }

  /// `start` is where the page starts, when a link in another window opened this one.
  private func show(folder: URL?, state: WindowState = WindowState(), start: PageStart? = nil) {
    let finder = PageFinder(pasteboard: findPasteboard)
    let model = FolderWindowModel(folder: folder, state: state, start: start, theme: theme, finder: finder)
    model.didChange = { [weak self] in self?.storeOpenFolders() }
    model.navigator.openWindow = { [weak self] in self?.open($0, start: $1, from: nil) }

    let inFront = NSApp.orderedWindows.first { window in controllers.contains { $0.window === window } }

    let controller = FolderWindowController(model: model, inFront: inFront) { [weak self] closed in
      self?.controllers.removeAll { $0 === closed }

      if self?.frontWindow.model === closed.model {
        self?.frontWindow.model = self?.controllers.last?.model
      }

      self?.storeOpenFolders()
    }

    controllers.append(controller)
    controller.showWindow(nil)
    folder.map(recentFolders.note)
    storeOpenFolders()
  }

  /// Rebuilt from the windows on every change, so they stay the only list.
  private func storeOpenFolders() {
    guard !isTerminating else {
      return
    }

    let open = OpenFolders(windows: controllers.compactMap { controller in
      controller.model.folder.map { OpenFolders.Window(folder: $0, state: controller.model.state) }
    })

    defaults.set(open.stored, forKey: Self.openFoldersKey)
  }

  private func isFolder(_ url: URL) -> Bool {
    var isDirectory: ObjCBool = false
    return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) && isDirectory.boolValue
  }

}

// MARK: NSOpenSavePanelDelegate

extension AppDelegate: NSOpenSavePanelDelegate {
  func panel(_: Any, shouldEnable url: URL) -> Bool {
    OpenDialogChoice.window(for: url, reader: reader) != nil
  }
}
