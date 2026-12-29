import AppKit
import Testing
@testable import ViewmasterApp

/// The whole app, running in the test process with its real menus and one window on a
/// folder of its own. An app runs once per process, so its tests share it and take turns
/// (`OneAtATime`).
@MainActor
final class TestApp {

  // MARK: Lifecycle

  private init() async throws {
    // Never in the Dock, and never in front of what he's doing.
    NSApplication.shared.setActivationPolicy(.accessory)
    folder = try TestFolder(files: ["note.md": "# Note\n\nA needle, and a needle.", "other.md": "# Other"])
    mac = TestSurroundings(defaultFolder: folder.url)

    // From the run loop, not a task: the app's own loop never returns, and tasks go on inside it.
    RunLoop.main.perform { [surroundings = mac.surroundings] in
      MainActor.assumeIsolated {
        HandedOver.$surroundings.withValue(surroundings) { ViewmasterApp.main() }
      }
    }

    try await wait { mac.controllers.first != nil && NSApp.mainMenu != nil }
    try window.becomeMain()
    try await show("note.md")
    try await PageCoverage.follow(#require(model.finder.script.page))
  }

  // MARK: Internal

  let mac: TestSurroundings
  let folder: TestFolder

  var model: FolderWindowModel {
    get throws { try #require(mac.controllers.first?.model) }
  }

  var window: NSWindow {
    get throws { try #require(mac.controllers.first?.window) }
  }

  /// The app with `note.md` showing, nothing selected or searched for.
  static func showingNote() async throws -> TestApp {
    let app = try await start.value
    let finder = try app.model.finder
    finder.didType("")
    finder.close()
    try await app.wait { try app.window.views(NSSearchField.self).isEmpty }

    // Loaded afresh, so it has no selection. Taking the last test's away wasn't enough: WebKit puts it
    // back as the page gets the keyboard back from the find bar, sometimes only a moment later.
    try await app.show("other.md")
    try await app.show("note.md")
    try await app.wait { !finder.hasSelection }
    return app
  }

  /// Starts the app if it isn't running. Every window test needs it: without a running app, AppKit
  /// stops the main loop when it's sent an event, which ends the whole test run.
  static func run() async throws {
    try #require(OneAtATime.hasTurn, "A suite that uses a window needs @Suite(.oneAtATime).")
    _ = try await start.value
  }

  /// Opens the find bar, and waits until its field has the keyboard.
  func openFind() async throws {
    try model.finder.open()
    try await wait { try window.firstResponder is NSTextView }
  }

  /// Selects the page's heading. The page takes the keyboard first, as it does from a click; WebKit
  /// drops the selection of a page that's losing it.
  func selectHeading() async throws {
    let finder = try model.finder
    let page = try #require(finder.script.page)
    try window.makeFirstResponder(page)
    _ = try await page.evaluateJavaScript("getSelection().selectAllChildren(document.querySelector('h1')); true")
    try await wait { finder.hasSelection }
  }

  /// Shows a file and waits for its page.
  func show(_ name: String) async throws {
    let model = try model
    model.navigator.didAsk(for: folder.file(name), start: .top)

    try await wait {
      model.pageFile?.lastPathComponent == name && !model.isShowingSource
        && model.finder.isPageShown && !model.loader.isPageBusy
    }
  }

  /// The item with this title, up to date, as it is when its menu opens; nil when there's none.
  func item(_ title: String) throws -> NSMenuItem? {
    let menu = try #require(NSApp.mainMenu)
    MenuShortcuts.update(menu)
    return items(in: menu).first { $0.title == title }
  }

  func isEnabled(_ title: String) throws -> Bool {
    let found = try item(title)
    return try #require(found, "There's no “\(title)”.").isEnabled
  }

  /// Chooses the item with this title from its menu, once it can be: SwiftUI's menus catch up with
  /// the window a moment later.
  func choose(_ title: String, sourceLocation: SourceLocation = #_sourceLocation) async throws {
    let problem = {
      let shown = (NSApp.mainMenu.map(self.items) ?? []).map { $0.isEnabled ? $0.title : "\($0.title) (dimmed)" }
      return "“\(title)” can't be chosen from \(shown)."
    }

    try await Wait.until(sourceLocation: sourceLocation, problem: problem) { try item(title)?.isEnabled == true }
    let found = try item(title)
    let chosen = try #require(found)
    let menu = try #require(chosen.menu)
    menu.performActionForItem(at: menu.index(of: chosen))
  }

  /// Presses a key with ⌘, in this app alone.
  func press(_ key: String, with modifiers: NSEvent.ModifierFlags = []) throws {
    let event = try #require(NSEvent.keyEvent(
      with: .keyDown,
      location: .zero,
      modifierFlags: modifiers.union(.command),
      timestamp: ProcessInfo.processInfo.systemUptime,
      windowNumber: window.windowNumber,
      context: nil,
      characters: key,
      charactersIgnoringModifiers: key,
      isARepeat: false,
      keyCode: 0,
    ))

    NSApp.postEvent(event, atStart: false)
  }

  func wait(
    sourceLocation: SourceLocation = #_sourceLocation,
    until isDone: () async throws -> Bool,
  ) async throws {
    try await Wait.until(sourceLocation: sourceLocation, isDone)
  }

  // MARK: Private

  private static let start = Task { try await TestApp() }

  private func items(in menu: NSMenu) -> [NSMenuItem] {
    menu.items.flatMap { [$0] + ($0.submenu.map(items) ?? []) }
  }

}
