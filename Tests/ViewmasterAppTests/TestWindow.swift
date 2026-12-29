import AppKit
import Testing
import ViewmasterCore
@testable import ViewmasterApp

/// The app's own folder window, on a folder made for one test and removed with it.
/// Clicks and typing go to this window alone, through the controls' own event handling.
@MainActor
final class TestWindow {

  // MARK: Lifecycle

  /// Opens `folderName` holding `files`, and returns once the first one's page is showing.
  init(folderName: String = "Notes", files: KeyValuePairs<String, String> = ["note.md": "# Note"]) async throws {
    try await TestApp.run()

    contents = try TestFolder(named: folderName, files: files)
    folder = contents.url

    // His own search text, which Mac apps share, stays as it is.
    pasteboard = NSPasteboard.withUniqueName()
    finder = PageFinder(pasteboard: FindPasteboard(board: pasteboard))

    model = try FolderWindowModel(
      folder: folder,
      state: WindowState(selection: files.first.map { [folder] in folder.appending(path: $0.key) }),
      theme: .success(TestTheme.files()),
      finder: finder,
    )

    controller = FolderWindowController(model: model, defaults: .standard, inFront: nil) { _ in }
    window = try #require(controller.window)
    window.showForTest()

    try await waitForPage()
    try await PageCoverage.follow(#require(finder.script.page))
  }

  isolated deinit {
    PageCoverage.save(from: finder.script.page)
    controller.close()
    pasteboard.releaseGlobally()
  }

  // MARK: Internal

  let folder: URL
  let window: NSWindow
  let finder: PageFinder
  let model: FolderWindowModel

  /// Whether the page can be seen: in the window, with room, and neither hidden nor under a spinner.
  var isPageInSight: Bool {
    finder.script.page.map { page in
      page.window === window && !page.isHiddenOrHasHiddenAncestor && page.visibleRect.width > 300 && !model.loader.isWaiting
    } ?? false
  }

  /// Shows another file and waits for its page.
  func select(_ name: String) async throws {
    model.navigator.didAsk(for: folder.appending(path: name), start: .top)
    try await waitForPage()
  }

  /// Saves a file in the folder, as another app would.
  func save(_ text: String, to name: String) throws {
    try Data(text.utf8).write(to: folder.appending(path: name))
  }

  /// Every view of one kind in the window, its toolbar and bars included.
  func views<Kind: NSView>(_ kind: Kind.Type) -> [Kind] {
    window.views(kind)
  }

  /// Presses and releases the mouse on the button with this title, or the segment with this tip.
  func click(_ name: String) throws {
    if let button = views(NSButton.self).first(where: { $0.title == name }) {
      try click(button, at: 0.5)
      return
    }

    let (control, index) = try #require(segment(withTip: name), "There's no “\(name)” to click.")
    try click(control, at: (Double(index) + 0.5) / Double(control.segmentCount))
  }

  /// Presses and releases the mouse at a place in the window. Some controls wait for the button to come
  /// up before they're done with it going down, so that's already on its way; others, and other versions
  /// of macOS, leave it to be sent after.
  func click(at place: NSPoint, clicks: Int = 1) throws {
    try NSApp.postEvent(mouse(.leftMouseUp, at: place, clicks: clicks), atStart: true)
    try window.sendEvent(mouse(.leftMouseDown, at: place, clicks: clicks))

    if let up = NSApp.nextEvent(matching: .leftMouseUp, until: nil, inMode: .eventTracking, dequeue: true) {
      window.sendEvent(up)
    }
  }

  /// Whether the segment with this tip can be clicked.
  func isEnabled(_ tip: String) throws -> Bool {
    let (control, index) = try #require(segment(withTip: tip), "There's no “\(tip)”.")
    return control.isEnabled && control.isEnabled(forSegment: index)
  }

  /// Types into whatever has the keyboard, replacing what's selected.
  func type(_ text: String) throws {
    let editor = try #require(window.firstResponder as? NSTextView, "Nothing that takes text has the keyboard.")
    editor.insertText(text, replacementRange: editor.selectedRange())
  }

  /// A key's command, such as Return's or Escape's, sent to whatever has the keyboard, with these keys
  /// held down as the app's current event says.
  func press(_ command: Selector, holding modifiers: NSEvent.ModifierFlags = []) throws {
    let editor = try #require(window.firstResponder as? NSTextView, "Nothing that takes text has the keyboard.")

    try NSApp.postEvent(#require(NSEvent.keyEvent(
      with: .keyDown,
      location: .zero,
      modifierFlags: modifiers,
      timestamp: ProcessInfo.processInfo.systemUptime,
      windowNumber: window.windowNumber,
      context: nil,
      characters: "",
      charactersIgnoringModifiers: "",
      isARepeat: false,
      keyCode: 0,
    )), atStart: true)

    _ = NSApp.nextEvent(matching: .keyDown, until: nil, inMode: .default, dequeue: true)
    editor.doCommand(by: command)
  }

  /// The mouse's button going down or up at a place in the window.
  func mouse(_ type: NSEvent.EventType, at place: NSPoint, clicks: Int = 1) throws -> NSEvent {
    try #require(NSEvent.mouseEvent(
      with: type,
      location: place,
      modifierFlags: [],
      timestamp: ProcessInfo.processInfo.systemUptime,
      windowNumber: window.windowNumber,
      context: nil,
      eventNumber: 0,
      clickCount: clicks,
      pressure: 1,
    ))
  }

  /// Waits until a line of JavaScript gives this answer in the page. That's whichever page is showing
  /// each time: leaving one that's still loading gives the next a web view of its own.
  func waitForPage(_ script: String, toBe expected: String) async throws {
    let start = ContinuousClock.now
    var answer: String?

    while true {
      answer = try await finder.script.page?.evaluateJavaScript("String(\(script))") as? String

      guard answer != expected else {
        return
      }

      try #require(ContinuousClock.now - start < Wait.limit, "The page says “\(answer ?? "nothing")”, not “\(expected)”.")

      // The page needs the processor more than the question does.
      try await Task.sleep(for: .milliseconds(10))
    }
  }

  /// The page's next frames come from a timer, since a window that another one covers draws none. The page uses them
  /// to make a scroll again that WebKit lost right after a change of size (spec 005, research).
  func drawFrames() async throws {
    try await run("window.requestAnimationFrame = (frame) => setTimeout(frame, 10)")
  }

  /// Waits for something the window does in its own time; fails after a generous limit.
  func wait(
    sourceLocation: SourceLocation = #_sourceLocation,
    until isDone: () async throws -> Bool,
  ) async throws {
    try await Wait.until(sourceLocation: sourceLocation, isDone)
  }

  // MARK: Private

  /// Removes the folder from the disk when this window goes.
  private let contents: TestFolder
  private let pasteboard: NSPasteboard
  private let controller: FolderWindowController

  /// The file he chose is the page showing, loaded and there to see, with the toolbar caught up.
  private func waitForPage() async throws {
    try await wait {
      model.navigator.isShowingPage && model.canResize(.step(.bigger)) && isPageInSight
        && finder.isPageShown && !model.loader.isPageBusy
        && ["Make text bigger", "Zoom in"].contains { segment(withTip: $0).map { $0.isEnabled(forSegment: $1) } == true }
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
    try click(at: control.convert(NSPoint(x: control.bounds.width * share, y: control.bounds.midY), to: nil))
  }

}
