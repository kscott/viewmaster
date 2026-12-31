import Foundation
import Testing
import ViewmasterCore
import WebKit
@testable import ViewmasterApp

/// How an HTML file loads, zooms, and comes back from trouble (spec 011). `PageViewSpec` has the pages
/// Viewmaster writes.
@Suite(.oneAtATime)
struct PageCoordinatorSpec {
  @MainActor
  struct Loading {
    @Test
    func `pictures, styles and scripts beside the page and above it load`() async throws {
      let html = """
        <link rel=stylesheet href="../look.css"><script src="act.js"></script><img src="dot.svg"><p>Page
        """

      let pane = try await QuietPane(files: [
        "site/page.html": html,
        "look.css": "p { color: rgb(1, 2, 3) }",
        "site/act.js": "window.acted = true",
        "site/dot.svg": "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"7\" height=\"7\"/>",
      ])

      let loaded = "[getComputedStyle(document.querySelector('p')).color, window.acted, document.images[0].naturalWidth]"
      try await pane.waitForPage(loaded, toBe: "rgb(1, 2, 3),true,7")
    }

    @Test
    func `a picture the web never sends doesn't hold the page up`() async throws {
      let web = try await SilentServer()
      let pane = try await QuietPane(files: ["page.html": "<img src=\"\(web.address(of: "slow.png"))\"><p>Page"])
      try await pane.wait { web.wasAsked }
      #expect(try await pane.ask("document.readyState") == "interactive")
    }

    @Test
    func `the page is left as it was made`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<!doctype html><html><head></head><body><p>Page</p></body></html>"])
      #expect(try await pane.ask("document.documentElement.outerHTML") == "<html><head></head><body><p>Page</p></body></html>")
    }

    @Test
    func `going from a note to an HTML file and back gives each its own web view`() async throws {
      let pane = try await QuietPane(files: ["note.md": "# Note", "page.html": "<p>Page"])
      try await pane.select("page.html")
      let page = try pane.page
      try await pane.select("note.md")
      #expect(try [page.scriptWorld, pane.page.scriptWorld] == [.viewmaster, .page])
    }
  }

  @MainActor
  struct Zooming {
    @Test
    func `the size items zoom the whole page`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<p>Page"])
      pane.model.resize(.step(.bigger))
      try await pane.wait { try pane.page.pageZoom == 1.15 }
    }

    @Test
    func `Back finds the page zoomed as he left it`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<p>Page", "other.html": "<p>Other"])
      pane.model.resize(.step(.bigger))
      try await pane.select("other.html")
      pane.model.navigator.go(.back)
      try await pane.waitToShow("page.html")
      #expect(try pane.page.pageZoom == 1.15)
    }
  }

  @MainActor
  struct Trouble {
    @Test
    func `an HTML file that's gone by the time it's loaded says so`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<p>Page"])
      let gone = pane.folder.file("gone.html")
      let page = RenderedPage(id: PageID(item: gone, form: .page), contents: .file(version: "", script: ""), file: gone)
      try #require(pane.page.navigationDelegate as? PageCoordinator).show(page, in: pane.page)

      try await pane.wait {
        switch pane.model.content {
        case .problem(let problem):
          problem.itemName == "gone.html"
        default:
          false
        }
      }
    }

    @Test
    func `an HTML file that can't be closed off isn't loaded, and the window says so`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<p>Page"])
      let coordinator = try #require(pane.page.navigationDelegate as? PageCoordinator)
      let problem = CocoaError(.featureUnsupported)
      coordinator.scriptBlock = { throw problem }
      coordinator.webViewWebContentProcessDidTerminate(try pane.page)

      let said = PaneProblem(itemName: "page.html", kind: .unreadable(reason: problem.localizedDescription))
      try await pane.wait { pane.model.content == .problem(said) }
    }

    @Test
    func `a page whose process ended loads again, once`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<p>Page"])
      try await pane.run("window.isOld = true")
      try pane.page.navigationDelegate?.webViewWebContentProcessDidTerminate?(pane.page)
      try await pane.waitForPage("window.isOld", toBe: "undefined")
      try await pane.waitForPage()
      try pane.page.navigationDelegate?.webViewWebContentProcessDidTerminate?(pane.page)
      #expect(pane.model.content == .problem(PaneProblem(itemName: "page.html", kind: .pageStopped)))
    }
  }
}
