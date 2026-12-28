import AppKit
import ViewmasterCore
@testable import ViewmasterApp

// MARK: - TestSurroundings

/// Stands in for the rest of the Mac around one app delegate: settings and recent folders of its own,
/// windows shown without taking the keyboard, and dialogs kept instead of shown.
@MainActor
final class TestSurroundings {

  // MARK: Lifecycle

  init(defaultFolder: URL? = nil) {
    defaults.set(defaultFolder?.path, forKey: SettingsView.defaultFolderKey)
  }

  isolated deinit {
    for controller in controllers {
      controller.close()
    }

    defaults.removePersistentDomain(forName: name)
    pasteboard.releaseGlobally()
  }

  // MARK: Internal

  /// The window that's to count as the one he's using.
  var windowInFront: NSWindow?

  /// Every folder window shown, in order, closed ones included.
  private(set) var controllers = [FolderWindowController]()

  /// The Open dialogs asked for, each with the way to answer it.
  private(set) var dialogs = [(panel: NSOpenPanel, answer: @MainActor ([URL]) -> Void)]()

  private(set) var alerts = [NSAlert]()

  /// How many times Settings was opened.
  private(set) var settingsCount = 0

  lazy var defaults = UserDefaults(suiteName: name) ?? UserDefaults()
  lazy var recentFolders = RecentFolders(documents: TestDocuments())

  let updater = TestUpdater()
  private(set) lazy var updates = Updates { [updater] in TestUpdaterController(updater) }

  /// What's in each window, in the order they were shown.
  var shownItems: [URL?] {
    controllers.map(\.model.shownItem)
  }

  /// The folders stored for the next launch.
  var storedFolders: [String] {
    OpenFolders(stored: defaults.data(forKey: "openFolders")).windows.map(\.folder.lastPathComponent)
  }

  var surroundings: Surroundings {
    Surroundings(
      defaults: defaults,
      recentFolders: recentFolders,
      findPasteboard: FindPasteboard(board: pasteboard),
      updates: updates,
      theme: { Result { () throws(PaneProblem) in try TestTheme.files() } },
      ask: { [weak self] in self?.dialogs.append(($0, $1)) },
      warn: { [weak self] in self?.alerts.append($0) },
      openSettings: { [weak self] in self?.settingsCount += 1 },
      isInFront: { [weak self] in self?.windowInFront === $0 },
      show: { [weak self] in self?.show($0) },
    )
  }

  /// An app delegate that has finished launching here.
  func launch(handedIn: [URL] = []) -> AppDelegate {
    let delegate = AppDelegate(surroundings: surroundings)
    let note = Notification(name: NSApplication.didFinishLaunchingNotification)
    delegate.applicationWillFinishLaunching(note)
    delegate.application(NSApplication.shared, open: handedIn)
    delegate.applicationDidFinishLaunching(note)
    return delegate
  }

  // MARK: Private

  private let name = "ViewmasterAppTests-\(UUID().uuidString)"
  private let pasteboard = NSPasteboard.withUniqueName()

  private func show(_ controller: NSWindowController) {
    controller.window?.showForTest()

    if let controller = controller as? FolderWindowController {
      controllers.append(controller)
    }
  }

}

// MARK: - TestDocuments

/// A recent list that isn't the Mac's.
private final class TestDocuments: RecentDocuments {

  private(set) var recentDocumentURLs = [URL]()

  func noteNewRecentDocumentURL(_ url: URL) {
    recentDocumentURLs.removeAll { $0 == url }
    recentDocumentURLs.insert(url, at: 0)
  }

  func clearRecentDocuments(_: Any?) {
    recentDocumentURLs = []
  }

}
