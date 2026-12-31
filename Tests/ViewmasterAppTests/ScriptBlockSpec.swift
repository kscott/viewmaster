import Foundation
import Testing
import WebKit
@testable import ViewmasterApp

// MARK: - ScriptBlockSpec

/// What a page can load as a script with WebKit's own protection off, so that only Viewmaster's block is left to
/// stop it.
@Suite(.oneAtATime)
@MainActor
struct ScriptBlockSpec {

  // MARK: Internal

  @Test(arguments: ["secret.json", "secret.json?a.js", "secret.json#a.js", "SECRET2.JSON", "a.js.json", "secret.geojson"])
  func `a file that isn't a script can't be imported`(name: String) async throws {
    let page = try await Self.page(isBlocked: true)
    #expect(try await Self.word(in: name, as: "json", on: page) == "blocked")
  }

  @Test(arguments: ["secret.txt", "secret", "secret.json"])
  func `nor can its text`(name: String) async throws {
    let page = try await Self.page(isBlocked: true)
    #expect(try await Self.word(in: name, as: "text", on: page) == "blocked")
  }

  /// `HostilePageSpec` tries the same with text, which not every version of WebKit can import.
  @Test
  func `without the block it could`() async throws {
    let page = try await Self.page(isBlocked: false)
    #expect(try await Self.word(in: "secret.json", as: "json", on: page).contains("swordfish"))
  }

  @Test
  func `a page's scripts still run`() async throws {
    let page = try await Self.page(isBlocked: true)
    #expect(try await page.evaluateJavaScript("[window.first, window.second, window.third].join()") as? String == "1,2,3")
  }

  // MARK: Private

  private static let json = "{ \"word\": \"swordfish\" }"

  private static func page(isBlocked: Bool) async throws -> WKWebView {
    let folder = try TestFolder(files: [
      "page.html": """
        <!doctype html><title>Page</title>
        <script src="first.js"></script><script src="second.js?v=2"></script><script src="third.mjs"></script>
        """,
      "first.js": "window.first = 1",
      "second.js": "window.second = 2",
      "third.mjs": "window.third = 3",
      "secret.json": json,
      "SECRET2.JSON": json,
      "a.js.json": json,
      "secret.geojson": json,
      "secret.txt": "swordfish",
      "secret": "swordfish",
    ])

    let configuration = WKWebViewConfiguration()
    configuration.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
    configuration.setValue(true, forKey: "allowUniversalAccessFromFileURLs")

    if isBlocked {
      try await configuration.userContentController.add(ScriptBlock.rules())
    }

    let page = KeptPage(folder: folder, configuration: configuration)
    page.loadFileURL(folder.file("page.html"), allowingReadAccessTo: URL(filePath: "/"))
    let isLoaded = "document.title === 'Page' && document.readyState === 'complete'"
    try await Wait.until { try await page.evaluateJavaScript(isLoaded) as? Bool == true }
    return page
  }

  /// What importing the file gives the page's script.
  private static func word(in name: String, as type: String, on page: WKWebView) async throws -> String {
    let script = """
      try {
        const file = await import(new URL(name, location), { with: { type } });
        return JSON.stringify(file.default)
      } catch {
        return "blocked"
      }
      """

    let answer = try await page.callAsyncJavaScript(script, arguments: ["name": name, "type": type], contentWorld: .page)
    return try #require(answer as? String)
  }

}

// MARK: - KeptPage

/// A web view that keeps the folder its page is in for as long as it's there.
private final class KeptPage: WKWebView {

  // MARK: Lifecycle

  init(folder: TestFolder, configuration: WKWebViewConfiguration) {
    self.folder = folder
    super.init(frame: NSRect(x: 0, y: 0, width: 800, height: 600), configuration: configuration)
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) {
    nil
  }

  // MARK: Private

  private let folder: TestFolder

}
