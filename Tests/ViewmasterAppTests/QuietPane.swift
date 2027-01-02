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

  /// Shows the first of `pdfs`, or else of `files`, and returns once its page can be seen. With `isDark` nil it
  /// follows the Mac. `state` is what the window remembers, apart from what's selected.
  init(
    files: KeyValuePairs<String, String> = [:],
    pdfs: KeyValuePairs<String, Data> = [:],
    isDark: Bool? = nil,
    state: WindowState = WindowState(),
  ) async throws {
    // The PDF viewer takes its clicks as the app's own events.
    if pdfs.first != nil {
      try await TestApp.run()
    }

    folder = try TestFolder(files: files, pdfs: pdfs)
    finder = PageFinder(pasteboard: FindPasteboard(board: pasteboard))

    var state = state

    if let name = pdfs.first?.key ?? files.first?.key {
      let remembered = state
      state.selection = folder.file(name)
      state.place = remembered.place.map { [folder] in PagePlace(file: folder.file(name), position: $0.position) }
      state.zoom = remembered.zoom
      state.showsThumbnails = remembered.showsThumbnails
    }

    model = try FolderWindowModel(
      folder: folder.url,
      state: state,
      theme: .success(TestTheme.files()),
      finder: finder,
    )

    window = KeyWindow(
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

    if let webView = finder.webView {
      try await PageCoverage.follow(webView)
    }
  }

  isolated deinit {
    PageCoverage.save(from: finder.webView)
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
    get throws { try #require(finder.webView) }
  }

  /// The Mac's PDF viewer, while a PDF shows.
  var viewer: GuardedPDFView {
    get throws { try #require(shownViewer) }
  }

  /// The name of the file whose page is in the web view, or the PDF viewer.
  var shownName: String? {
    finder.webView?.url?.lastPathComponent ?? model.pageFile?.lastPathComponent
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
      model.page?.id == model.documentID && !model.loader.isPageBusy
        && (finder.webView ?? shownViewer)?.isHidden == false
    }
  }

  /// Waits, with the pane drawn again each time: a window that never appears doesn't do that by itself.
  func wait(
    sourceLocation: SourceLocation = #_sourceLocation,
    problem: () -> String = { "It never got there." },
    until isDone: () async throws -> Bool,
  ) async throws {
    try await Wait.until(sourceLocation: sourceLocation, problem: problem) {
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
    window.contentView?.layoutSubtreeIfNeeded()
    try await Task.sleep(for: .milliseconds(300))
    window.contentView?.layoutSubtreeIfNeeded()

    if finder.webView != nil {
      _ = try await ask("1")
    }
  }

  // MARK: Private

  /// His own search text, which Mac apps share, stays as it is.
  private let pasteboard = NSPasteboard.withUniqueName()

  private var shownViewer: GuardedPDFView? {
    window.views(GuardedPDFView.self).first
  }

}

// MARK: - KeyWindow

/// The PDF viewer takes clicks only in the window in front, which one that never appears can't be.
final class KeyWindow: NSWindow {
  /// A screen for it to say it's on.
  var otherScreen: NSScreen?

  override var isKeyWindow: Bool {
    true
  }

  override var screen: NSScreen? {
    otherScreen ?? super.screen
  }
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
      showsThumbnails: model.state.showsThumbnails,
      didScroll: model.didScroll,
      loader: model.loader,
      finder: model.finder,
      navigator: model.navigator,
    )
  }
}
