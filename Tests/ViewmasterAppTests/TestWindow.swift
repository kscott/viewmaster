import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

/// The app's own folder window, invisible, on a folder made for one test and removed with it.
@MainActor
final class TestWindow {

  // MARK: Lifecycle

  /// Opens `folderName` holding one note, and returns once the note's page is showing.
  init(folderName: String = "Notes", note: String = "# Note") async throws {
    // Never in the Dock, and never in front of what he's doing.
    NSApplication.shared.setActivationPolicy(.accessory)

    home = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    let folder = home.appending(path: folderName, directoryHint: .isDirectory)
    let noteFile = folder.appending(path: "note.md")
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    try Data(note.utf8).write(to: noteFile)

    // Core's resources sit beside the test bundle.
    let products = Bundle(for: FolderWindowController.self).bundleURL.deletingLastPathComponent()
    let theme = try ThemeFiles(theme: .github, resources: products)

    model = FolderWindowModel(
      folder: folder,
      state: WindowState(selection: noteFile),
      theme: .success(theme),
      finder: PageFinder(pasteboard: FindPasteboard()),
    )

    controller = FolderWindowController(model: model, inFront: nil) { _ in }

    let window = try #require(controller.window)
    window.alphaValue = 0
    window.orderBack(nil)

    try await wait { self.model.navigator.isShowingPage && self.model.canResize(.step(.bigger)) }
  }

  isolated deinit {
    controller.close()
    try? FileManager.default.removeItem(at: home)
  }

  // MARK: Internal

  let model: FolderWindowModel
  let controller: FolderWindowController

  /// Every view of one kind in the window, front to back in the order they were added.
  func views<Kind: NSView>(_: Kind.Type) -> [Kind] {
    func all(in view: NSView) -> [NSView] {
      [view] + view.subviews.flatMap(all)
    }

    return controller.window?.contentView.map(all)?.compactMap { $0 as? Kind } ?? []
  }

  /// Waits for something the window does in its own time; fails after a generous limit.
  func wait(until isDone: () -> Bool) async throws {
    let start = ContinuousClock.now

    while !isDone() {
      try #require(ContinuousClock.now - start < .seconds(20), "The window never got there.")
      try await Task.sleep(for: .milliseconds(10))
    }
  }

  // MARK: Private

  private let home: URL

}
