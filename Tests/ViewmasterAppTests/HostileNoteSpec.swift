import Foundation
import Testing
import WebKit
@testable import ViewmasterApp

/// A note's own HTML shows, but no script in it runs: only Viewmaster's do. Each way of running one is also
/// tried in a plain web view, where it has to work, or the test would prove nothing.
@Suite(.oneAtATime)
struct HostileNoteSpec {

  // MARK: Internal

  @Test(arguments: attacks)
  @MainActor
  func `a script in a note never runs`(note: String) async throws {
    let pane = try await QuietPane(files: ["note.md": note, "beside.js": "window.didRun = true"])
    try await Self.clickLink(in: pane.page)
    try await pane.settle()
    #expect(try await pane.ask("window.didRun") == "undefined")
  }

  @Test(arguments: attacks)
  @MainActor
  func `in a plain web view it would`(note: String) async throws {
    let folder = try TestFolder(files: ["page.html": "<title>Page</title>\(note)", "beside.js": "window.didRun = true"])
    let page = WKWebView(frame: NSRect(x: 0, y: 0, width: 800, height: 600))
    page.loadFileURL(folder.file("page.html"), allowingReadAccessTo: folder.url)
    let isLoaded = "document.title === 'Page' && document.readyState === 'complete'"
    try await Wait.until { try await page.evaluateJavaScript(isLoaded) as? Bool == true }
    try await Self.clickLink(in: page)
    try await Wait.until { try await page.evaluateJavaScript("window.didRun === true") as? Bool == true }
  }

  @Test
  @MainActor
  func `a script added to a note while it shows doesn't run either`() async throws {
    let pane = try await QuietPane(files: ["note.md": "# Before"])
    try Data("# After\n\n\(Self.attacks.joined(separator: "\n\n"))".utf8).write(to: pane.folder.file("note.md"))
    try await pane.waitForPage("document.querySelector('h1')?.textContent", toBe: "After")
    try await pane.settle()
    #expect(try await pane.ask("window.didRun") == "undefined")
  }

  // MARK: Private

  private static let attacks = [
    "<script>window.didRun = true</script>",
    "<script src=\"beside.js\"></script>",
    "<img src=\"gone.png\" onerror=\"window.didRun = true\">",
    "<svg onload=\"window.didRun = true\"></svg>",
    "<a href=\"javascript:void(window.didRun = true)\">Link</a>",
  ]

  /// For the attack that waits for a click.
  @MainActor
  private static func clickLink(in page: WKWebView) async throws {
    if try await page.evaluateJavaScript("document.links.length > 0") as? Bool == true {
      try await page.click("Link")
    }
  }

}
