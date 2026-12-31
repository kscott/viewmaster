import AppKit
import SwiftUI
import Testing
import ViewmasterCore
import WebKit
@testable import ViewmasterApp

// MARK: - QuietPane

/// The app's own pane, on a folder made for one test, in a window that never appears: for what a page does,
/// which needs neither the screen nor the keyboard. `TestWindow` has the rest of the window.
@MainActor
final class QuietPane {

  // MARK: Lifecycle

  /// Shows the first of `files`, and returns once its page can be seen. With `isDark` nil it follows the Mac.
  init(files: KeyValuePairs<String, String>, isDark: Bool? = nil) async throws {
    folder = try TestFolder(files: files)
    finder = PageFinder(pasteboard: FindPasteboard(board: pasteboard))

    model = try FolderWindowModel(
      folder: folder.url,
      state: WindowState(selection: files.first.map { [folder] in folder.file($0.key) }),
      theme: .success(TestTheme.files()),
      finder: finder,
    )

    window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
      styleMask: .titled,
      backing: .buffered,
      defer: true,
    )

    model.navigator.otherApps.open = { [weak self] in
      self?.opened.append($0)
      return true
    }

    window.isReleasedWhenClosed = false
    window.appearance = isDark.flatMap { NSAppearance(named: $0 ? .darkAqua : .aqua) }
    window.contentView = NSHostingView(rootView: ShownPane(model: model))

    try await waitForPage()
    try await PageCoverage.follow(page)
  }

  isolated deinit {
    PageCoverage.save(from: finder.script.page)
    window.contentView = nil
    pasteboard.releaseGlobally()
  }

  // MARK: Internal

  let folder: TestFolder
  let model: FolderWindowModel
  let finder: PageFinder
  let window: NSWindow

  /// What was handed to other apps.
  private(set) var opened = [URL]()

  var page: WKWebView {
    get throws { try #require(finder.script.page) }
  }

  /// The name of the file whose page is in the web view.
  var shownName: String? {
    finder.script.page?.url?.lastPathComponent
  }

  /// Shows another file and waits for its page.
  func select(_ name: String) async throws {
    model.navigator.didAsk(for: folder.file(name), start: .top)
    try await waitForPage()
  }

  /// Waits until this file's page has been gone to, and has loaded.
  func waitToShow(_ name: String, sourceLocation: SourceLocation = #_sourceLocation) async throws {
    try await wait(sourceLocation: sourceLocation) { model.selectedItem?.name == name && shownName == name }
    try await waitForPage()
  }

  func waitForPage() async throws {
    try await wait {
      model.page?.id == model.documentID && !model.loader.isPageBusy && finder.script.page?.isHidden == false
    }
  }

  /// Waits, with the pane drawn again each time: a window that never appears doesn't do that by itself.
  func wait(sourceLocation: SourceLocation = #_sourceLocation, until isDone: () async throws -> Bool) async throws {
    try await Wait.until(sourceLocation: sourceLocation) {
      window.contentView?.layoutSubtreeIfNeeded()
      return try await isDone()
    }
  }

  /// What a line of JavaScript, run as the page's own, comes to.
  func ask(_ script: String) async throws -> String {
    let answer = try await page.evaluateJavaScript("String(\(script))")
    return try #require(answer as? String)
  }

  func waitForPage(_ script: String, toBe expected: String, sourceLocation: SourceLocation = #_sourceLocation) async throws {
    var answer: String?

    try await Wait.until(
      sourceLocation: sourceLocation,
      problem: { "The page says “\(answer ?? "nothing")”, not “\(expected)”." },
    ) {
      window.contentView?.layoutSubtreeIfNeeded()
      answer = try? await ask(script)
      return answer == expected
    }
  }

  func run(_ script: String) async throws {
    _ = try await page.evaluateJavaScript("\(script); true")
  }

  /// Gives whatever the page set off time to happen, for tests that nothing does.
  func settle() async throws {
    try await Task.sleep(for: .milliseconds(300))
    _ = try await ask("1")
  }

  // MARK: Private

  /// His own search text, which Mac apps share, stays as it is.
  private let pasteboard = NSPasteboard.withUniqueName()

}

// MARK: - ShownPane

/// The pane as the window's own column has it.
private struct ShownPane: View {
  let model: FolderWindowModel

  var body: some View {
    PaneView(
      content: model.content,
      theme: .github,
      documentID: model.documentID,
      textSize: model.textSize,
      zoom: model.zoom,
      pageZoom: model.pageZoom,
      didScroll: model.didScroll,
      loader: model.loader,
      finder: model.finder,
      navigator: model.navigator,
    )
  }
}
