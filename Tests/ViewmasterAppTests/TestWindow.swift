import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

/// The app's own folder window, invisible, on a folder made for one test and removed with it.
/// Clicks and typing go to this window alone, through the controls' own event handling.
@MainActor
final class TestWindow {

  // MARK: Lifecycle

  /// Opens `folderName` holding `files`, and returns once the first one's page is showing.
  init(folderName: String = "Notes", files: KeyValuePairs<String, String> = ["note.md": "# Note"]) async throws {
    // Never in the Dock, and never in front of what he's doing.
    NSApplication.shared.setActivationPolicy(.accessory)

    home = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString, directoryHint: .isDirectory)
    folder = home.appending(path: folderName, directoryHint: .isDirectory)
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)

    for (name, text) in files {
      try Data(text.utf8).write(to: folder.appending(path: name))
    }

    // Core's resources sit beside the test bundle.
    let products = Bundle(for: FolderWindowController.self).bundleURL.deletingLastPathComponent()
    let theme = try PageCoverage.theme.map { try ThemeFiles(theme: .github, directory: $0) }
      ?? ThemeFiles(theme: .github, resources: products)

    // His own search text, which Mac apps share, stays as it is.
    pasteboard = NSPasteboard.withUniqueName()
    finder = PageFinder(pasteboard: FindPasteboard(board: pasteboard))

    model = FolderWindowModel(
      folder: folder,
      state: WindowState(selection: files.first.map { [folder] in folder.appending(path: $0.key) }),
      theme: .success(theme),
      finder: finder,
    )

    controller = FolderWindowController(model: model, inFront: nil) { _ in }
    window = try #require(controller.window)
    window.alphaValue = 0
    window.orderBack(nil)

    try await waitForPage()
    try await PageCoverage.follow(#require(finder.script.page))
  }

  isolated deinit {
    PageCoverage.save(from: finder.script.page)
    controller.close()
    pasteboard.releaseGlobally()
    try? FileManager.default.removeItem(at: home)
  }

  // MARK: Internal

  let folder: URL
  let window: NSWindow
  let finder: PageFinder
  let model: FolderWindowModel

  /// Shows another file and waits for its page.
  func select(_ name: String) async throws {
    model.navigator.didAsk(for: folder.appending(path: name), start: .top)
    try await waitForPage()
  }

  /// Every view of one kind in the window, its toolbar and bars included.
  func views<Kind: NSView>(_: Kind.Type) -> [Kind] {
    func all(in view: NSView) -> [NSView] {
      [view] + view.subviews.flatMap(all)
    }

    return window.contentView?.superview.map(all)?.compactMap { $0 as? Kind } ?? []
  }

  /// Presses and releases the mouse on the button with this title, or the segment with this tip.
  func click(_ name: String) throws {
    if let button = views(NSButton.self).first(where: { $0.title == name }) {
      try click(button, at: 0.5)
      return
    }

    let (control, segment) = try #require(segment(withTip: name), "There's no “\(name)” to click.")
    try click(control, at: (Double(segment) + 0.5) / Double(control.segmentCount))
  }

  /// Whether the segment with this tip can be clicked.
  func isEnabled(_ tip: String) throws -> Bool {
    let (control, segment) = try #require(segment(withTip: tip), "There's no “\(tip)”.")
    return control.isEnabled && control.isEnabled(forSegment: segment)
  }

  /// Types into whatever has the keyboard, replacing what's selected.
  func type(_ text: String) throws {
    let editor = try #require(window.firstResponder as? NSTextView, "Nothing that takes text has the keyboard.")
    editor.insertText(text, replacementRange: editor.selectedRange())
  }

  /// A key's command, such as Return's or Escape's, sent to whatever has the keyboard.
  func press(_ command: Selector) throws {
    let editor = try #require(window.firstResponder as? NSTextView, "Nothing that takes text has the keyboard.")
    editor.doCommand(by: command)
  }

  /// Waits until a line of JavaScript gives this answer in the page.
  func waitForPage(_ script: String, toBe expected: String) async throws {
    let page = try #require(finder.script.page)
    let start = ContinuousClock.now
    var answer = ""

    while answer != expected {
      try #require(ContinuousClock.now - start < .seconds(20), "The page says “\(answer)”, not “\(expected)”.")
      answer = try await page.evaluateJavaScript("String(\(script))") as? String ?? ""
    }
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
  private let pasteboard: NSPasteboard
  private let controller: FolderWindowController

  /// The file he chose is the page showing, loaded, with the toolbar caught up.
  private func waitForPage() async throws {
    try await wait {
      model.navigator.isShowingPage && model.canResize(.step(.bigger))
        && finder.isPageShown && finder.script.page?.isLoading == false
        && (try? isEnabled("Make text bigger")) == true
    }
  }

  private func segment(withTip tip: String) -> (NSSegmentedControl, Int)? {
    for control in views(NSSegmentedControl.self) {
      if let segment = (0..<control.segmentCount).first(where: { control.toolTip(forSegment: $0) == tip }) {
        return (control, segment)
      }
    }

    return nil
  }

  private func click(_ control: NSControl, at share: Double) throws {
    let place = NSPoint(x: control.bounds.width * share, y: control.bounds.midY)

    for type in [NSEvent.EventType.leftMouseDown, .leftMouseUp] {
      let event = try #require(NSEvent.mouseEvent(
        with: type,
        location: control.convert(place, to: nil),
        modifierFlags: [],
        timestamp: ProcessInfo.processInfo.systemUptime,
        windowNumber: window.windowNumber,
        context: nil,
        eventNumber: 0,
        clickCount: 1,
        pressure: 1,
      ))

      window.sendEvent(event)
    }
  }

}
