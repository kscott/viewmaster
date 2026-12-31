import Testing
import ViewmasterCore
import WebKit
@testable import ViewmasterApp

/// What the page's web view does when WebKit reports trouble, which can't be brought about for real: the
/// tests report it as WebKit does.
@Suite(.oneAtATime)
struct PageViewSpec {

  @MainActor
  struct Showing {
    @Test
    func `the page that follows a busy one is there to see`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "other.md": "# Other"])
      window.model.loader.didChangeColoring(isBusy: true)
      try await window.select("other.md")
      #expect(window.isPageInSight)
    }
  }

  @MainActor
  struct ProcessEnding {
    @Test
    func `an idle page whose process ended loads again`() async throws {
      let window = try await TestWindow()
      let page = try #require(window.finder.script.page)
      try await window.run("window.isOld = true")
      page.navigationDelegate?.webViewWebContentProcessDidTerminate?(page)
      try await window.wait { !window.model.loader.isPageBusy }
      try await window.waitForPage("window.isOld", toBe: "undefined")
    }

    @Test
    func `a page that was busy when its process ended says so`() async throws {
      let window = try await TestWindow()
      let page = try #require(window.finder.script.page)
      window.model.loader.didChangeColoring(isBusy: true)
      page.navigationDelegate?.webViewWebContentProcessDidTerminate?(page)
      #expect(window.model.content == .problem(PaneProblem(itemName: "note.md", kind: .pageStopped)))
    }
  }

  @MainActor
  struct Failing {
    @Test
    func `a page that can't be written says so where it would be`() async throws {
      let folder = try TestFolder()
      let page = WKWebView()
      let finder = PageFinder(pasteboard: FindPasteboard(board: NSPasteboard.withUniqueName()))
      let coordinator = PageCoordinator(finder: finder, navigator: PageNavigator(), caches: folder.file("note.md"))
      page.navigationDelegate = coordinator

      coordinator.show(
        RenderedPage(
          id: PageID(item: folder.url, form: .page),
          contents: .built(html: "", fragment: ""),
          file: folder.url,
        ),
        in: page,
      )

      try await Wait.until {
        let text = try await page.evaluateJavaScript("document.body?.textContent ?? ''") as? String
        return text?.hasPrefix("Viewmaster couldn’t prepare the page") == true
      }
    }

    @Test
    func `a page that fails to load isn't waited for`() async throws {
      let window = try await TestWindow()
      let page = try #require(window.finder.script.page)
      window.model.loader.willReloadPage()
      page.navigationDelegate?.webView?(page, didFail: nil, withError: URLError(.cannotOpenFile))
      #expect(!window.model.loader.isPageBusy)
    }

    @Test
    func `a page whose script is gone is loaded again to show a save`() async throws {
      let window = try await TestWindow()
      try await window.run("delete window.viewmaster")
      try window.save("# Saved", to: "note.md")
      try await window.waitForPage("document.querySelector('h1')?.textContent", toBe: "Saved")
    }
  }

}
