import AppKit
import Testing
import WebKit
@testable import ViewmasterApp
@testable import ViewmasterCore

/// What `page.js` does beside an HTML file (spec 011, contracts/page-script.md).
@Suite(.oneAtATime)
struct PageJSSpec {

  // MARK: Internal

  @MainActor
  struct Tint {
    @Test(arguments: [
      "<p>Plain",
      "<style>body { color: navy }</style><p>Styled",
      "<style>:root { background: transparent }</style><p>Clear",
    ])
    func `in dark mode a page with no background gets the tint`(html: String) async throws {
      let pane = try await QuietPane(files: ["page.html": html], isDark: true)
      try await pane.waitForPage(background, toBe: tint)
    }

    @Test(arguments: [
      "<style>body { background: white }</style><p>White",
      "<body bgcolor=white><p>White",
      "<style>html { background: linear-gradient(red, blue) }</style><p>Gradient",
      "<meta name=color-scheme content=\"light dark\"><p>Its own dark look",
      "<style>:root { color-scheme: dark }</style><p>Its own dark look",
    ])
    func `a page with a background or a dark look of its own is left alone`(html: String) async throws {
      let pane = try await QuietPane(files: ["page.html": html], isDark: true)
      #expect(try await pane.ask(background) != tint)
    }

    @Test
    func `in light mode there's none`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<p>Plain"], isDark: false)
      #expect(try await pane.ask(background) == "rgba(0, 0, 0, 0)")
    }

    @Test
    func `it goes when the page gets a background, and comes back after`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<p>Plain"], isDark: true)
      try await pane.run("document.body.style.background = 'white'")
      try await pane.waitForPage(background, toBe: "rgba(0, 0, 0, 0)")
      try await pane.run("document.body.style.background = ''")
      try await pane.waitForPage(background, toBe: tint)
    }

    /// Found out only when the fade ends: nothing on the page's own elements changes. A window that never
    /// appears draws no frames to fade in, so the test says when it's over.
    @Test
    func `it goes once a background has faded in`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<style>p { margin: 0 }</style><p>Fades"], isDark: true)
      try await pane.waitForPage(background, toBe: tint)
      try await pane.run("document.styleSheets[0].insertRule('body { background-color: white }')")
      try await pane.run("document.body.dispatchEvent(new TransitionEvent('transitionend', { bubbles: true }))")
      try await pane.waitForPage(background, toBe: "rgba(0, 0, 0, 0)")
    }

    @Test
    func `it follows the Mac to dark mode`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<p>Plain"], isDark: false)
      pane.window.appearance = NSAppearance(named: .darkAqua)
      try await pane.waitForPage(background, toBe: tint)
    }
  }

  @MainActor
  struct Links {
    @Test
    func `a link to another page is followed`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<a href=\"other.html\">Other</a>", "other.html": "<p>Other"])
      try await pane.page.click("Other")
      try await pane.waitToShow("other.html")
    }

    @Test
    func `a link to a file that isn't there says so`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<a href=\"gone.html\">Gone</a>"])
      try await pane.page.click("Gone")
      try await pane.wait { pane.model.navigator.statusLine?.text == "Can’t find “gone.html”" }
    }

    @Test
    func `a web link goes to its own app`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<a href=\"https://example.com/film\">Web</a>"])
      try await pane.page.click("Web")
      try await pane.wait { pane.opened.map(\.absoluteString) == ["https://example.com/film"] }
    }

    @Test
    func `a link the page handles itself leads nowhere else`() async throws {
      let html = "<a href=\"gone.html\" onclick=\"event.preventDefault(); document.title = 'Handled'\">Tab</a>"
      let pane = try await QuietPane(files: ["page.html": html])
      try await pane.page.click("Tab")
      try await pane.waitForPage("document.title", toBe: "Handled")
      try await pane.settle()

      // Where the link under the pointer goes, not that it's missing.
      #expect(pane.model.navigator.statusLine?.text == "gone.html")
    }

    @Test
    func `a link to a place in the page goes there, and Back returns`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<a href=\"#end\">End</a>\(tall)<h1 id=end>End of it</h1>\(tall)"])
      try await pane.page.click("End")
      try await pane.waitForPage("window.scrollY > 1000", toBe: "true")
      pane.model.navigator.go(.back)
      try await pane.waitForPage("window.scrollY", toBe: "0")
    }

    /// The page cancels the menu, so none shows, and goes there itself as Open Link would.
    @Test
    func `the link he opened a menu on is followed, however long he takes to pick it`() async throws {
      let html = "<body oncontextmenu=\"event.preventDefault(); document.title = 'Menu'\"><a href=\"other.html\">Other</a>"
      let pane = try await QuietPane(files: ["page.html": html, "other.html": "<p>Other"])
      try await pane.page.rightClick("Other")
      try await pane.waitForPage("document.title", toBe: "Menu")
      try await Task.sleep(for: .seconds(PageAction.leadsFor + 0.1))
      try await pane.run("location = 'other.html'")
      try await pane.waitToShow("other.html")
    }

    @Test
    func `his click in a frame can take the whole page somewhere`() async throws {
      let button = "<button style='width: 100%; height: 100px' onclick='top.location = &quot;other.html&quot;'>Go</button>"
      let pane = try await QuietPane(files: ["page.html": "<iframe srcdoc=\"\(button)\"></iframe>", "other.html": "<p>Other"])
      try await pane.page.clickFrame()
      try await pane.waitToShow("other.html")
    }

    @Test
    func `the link pointed at is told, in a drawing too`() async throws {
      let drawing = "<svg xmlns:xlink=\"http://www.w3.org/1999/xlink\"><a xlink:href=\"other.html\"><text>Other</text></a></svg>"
      let pane = try await QuietPane(files: ["page.html": drawing])
      try await pane.run("document.querySelector('text').dispatchEvent(new MouseEvent('mouseover', { bubbles: true }))")
      try await pane.wait { pane.model.navigator.statusLine?.text == "other.html" }
    }
  }

  @MainActor
  struct Places {
    @Test
    func `Back returns to the place he left`() async throws {
      let pane = try await QuietPane(files: ["page.html": tall, "other.html": "<p>Other"])
      try await pane.run("window.scrollTo(0, 700)")
      try await pane.wait { pane.model.place != nil }
      try await pane.select("other.html")
      pane.model.navigator.go(.back)
      try await pane.waitToShow("page.html")
      try await pane.waitForPage("window.scrollY", toBe: "700")
    }

    @Test
    func `a page too short to go to the place goes there once its pictures are in`() async throws {
      let web = try await SilentServer()
      let html = "<img src=\"\(try web.address(of: "slow.svg"))\">"
      let pane = try await QuietPane(files: ["other.html": "<p>Other", "page.html": html])
      let place = PageStart.place(.scrolled(PageOffset(down: 700)), size: .normal)
      pane.model.navigator.didAsk(for: pane.folder.file("page.html"), start: place)
      try await pane.waitToShow("page.html")
      try await pane.wait { web.wasAsked }
      web.answer(withDrawing: "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"10\" height=\"3000\"/>")
      try await pane.waitForPage("window.scrollY", toBe: "700")
    }

    @Test
    func `a save shows, at the same place`() async throws {
      let pane = try await QuietPane(files: ["page.html": tall])
      try await pane.run("window.scrollTo(0, 700)")
      try await pane.wait { pane.model.place != nil }
      try Data("<title>Saved</title>\(tall)".utf8).write(to: pane.folder.file("page.html"))
      try await pane.waitForPage("document.title + window.scrollY", toBe: "Saved700")
    }
  }

  @MainActor
  struct Changing {
    @Test
    func `Find looks again when the page changes itself`() async throws {
      let pane = try await QuietPane(files: ["page.html": "<p>relay"])
      pane.finder.open()
      pane.finder.didType("relay")
      try await pane.wait { pane.finder.label == "1 of 1" }
      try await pane.run("document.body.append('relay')")
      try await pane.wait { pane.finder.label == "1 of 2" }
    }
  }

  // MARK: Private

  private static let tint = "rgb(230, 229, 227)"
  private static let background = "getComputedStyle(document.documentElement).backgroundColor"
  private static let tall = "<div style=\"height: 3000px\">Tall</div>"

}
