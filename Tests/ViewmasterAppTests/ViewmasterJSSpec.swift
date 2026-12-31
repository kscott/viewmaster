import AppKit
import Testing
import ViewmasterCore
import WebKit
@testable import ViewmasterApp

/// `viewmaster.js`, in the page it's written for.
@Suite(.oneAtATime)
struct ViewmasterJSSpec {

  @MainActor
  struct Colors {

    // MARK: Internal

    @Test
    func `a code block is colored`() async throws {
      let window = try await TestWindow(files: ["note.md": "```swift\nlet answer = 42\n```"])
      try await window.waitForPage("document.querySelector('pre .hljs-keyword')?.textContent", toBe: "let")
    }

    @Test
    func `a file of code is colored`() async throws {
      let window = try await TestWindow(files: ["main.swift": "let answer = 42\n"])
      try await window.waitForPage("document.querySelector('.viewmaster-source .hljs-keyword')?.textContent", toBe: "let")
    }

    @Test
    func `coloring that takes too long is given up, and the page says so`() async throws {
      let window = try await TestWindow()
      try await window.run("viewmaster.update(`\(source(seconds: 0, perPiece: 0))`)")
      try await window.waitForPage("document.querySelector('.viewmaster-page-note')?.textContent", toBe: "No colors.")
    }

    @Test
    func `colors that would take too long to put in are left out`() async throws {
      let window = try await TestWindow()
      try await window.run("viewmaster.update(`\(source(seconds: 5, perPiece: 1000))`)")
      try await window.waitForPage("document.querySelector('.viewmaster-page-note')?.textContent", toBe: "No colors.")
    }

    @Test
    func `a save while the last one is being colored shows the newer text`() async throws {
      let window = try await TestWindow()
      let older = source(seconds: 5, perPiece: 0)
      try await window.run("viewmaster.update(`\(older)`); viewmaster.update('<p>Newer</p>')")
      try await window.waitForPage("document.getElementById('wrapper').textContent", toBe: "Newer")
    }

    // MARK: Private

    /// A file's source, too long to color at once, with these limits.
    private func source(seconds: Int, perPiece: Int) -> String {
      """
      <pre class="viewmaster-source" lang="swift" data-color-now="0" data-color-time="\(seconds)" \
      data-piece-time="\(perPiece)" data-no-colors="No colors."><code>let answer = 42</code></pre>
      """
    }

  }

  @MainActor
  struct Images {
    @Test
    func `one that doesn't load gives its description and address`() async throws {
      let window = try await TestWindow(files: ["note.md": "![A map](missing.png)"])
      try await window.waitForPage(
        "/^A map\\n.*missing.png$/.test(document.querySelector('.viewmaster-broken-image')?.title)",
        toBe: "true",
      )
    }

    @Test
    func `one with no address is stood in for at once`() async throws {
      let window = try await TestWindow()
      try await window.run("viewmaster.update('<img src=\"\">')")
      try await window.waitForPage("document.querySelectorAll('.viewmaster-broken-image').length", toBe: "1")
    }
  }

  @MainActor
  struct TaskItems {

    // MARK: Internal

    @Test
    func `a checkbox is drawn at full strength`() async throws {
      let window = try await TestWindow(files: ["note.md": "- [ ] Buy film"])
      try await window.waitForPage("\(Self.checkbox).matches(':enabled')", toBe: "true")
    }

    @Test
    func `checking one off is not yet supported`() async throws {
      let window = try await TestWindow(files: ["note.md": "- [ ] Buy film"])
      try await window.run("\(Self.checkbox).click()")
      try await window.waitForPage("\(Self.checkbox).checked", toBe: "false")
    }

    @Test
    func `Tab passes a checkbox by`() async throws {
      let window = try await TestWindow(files: ["note.md": "- [ ] Buy film"])
      try await window.waitForPage("\(Self.checkbox).tabIndex", toBe: "-1")
    }

    @Test
    func `VoiceOver says a checkbox is dimmed`() async throws {
      let window = try await TestWindow(files: ["note.md": "- [ ] Buy film"])
      try await window.waitForPage("\(Self.checkbox).ariaDisabled", toBe: "true")
    }

    // MARK: Private

    private static let checkbox = "document.querySelector('li input')"

  }

  @MainActor
  struct Pictures {

    // MARK: Internal

    @Test
    func `a small one is drawn at its own size`() async throws {
      let window = try await TestWindow(files: ["square.svg": square(100)])
      try await window.waitForPage(Self.width, toBe: "100")
    }

    @Test
    func `zooming in draws it bigger`() async throws {
      let window = try await TestWindow(files: ["square.svg": square(100)])
      window.model.resize(.step(.bigger))
      try await window.waitForPage("\(Self.width) > 100", toBe: "true")
    }

    @Test
    func `fitted, it fills the window`() async throws {
      let window = try await TestWindow(files: ["square.svg": square(100)])
      window.model.resize(.zoomToFit)
      try await window.waitForPage("\(Self.width) > 200", toBe: "true")
    }

    @Test
    func `a big one keeps the middle of the screen in the middle`() async throws {
      let window = try await TestWindow(files: ["square.svg": square(4000)])
      try await window.drawFrames()

      // Past the window's size, so there's somewhere to scroll.
      while try await zoomIn(window) < 50 { }
      try await window.waitForPage("(scrollTo(300, 500), `${scrollX}, ${scrollY}`)", toBe: "300, 500")
      try await window.run("window.before = \(Self.middle)")
      _ = try await zoomIn(window)

      try await window.waitForPage(
        """
        !window.before ? "loaded again" : \(Self.middle).every((share, at) => Math.abs(share - window.before[at]) < 0.001) \
        ? "kept" : `moved from ${window.before} to ${\(Self.middle)}`
        """,
        toBe: "kept",
      )
    }

    /// The page checks its place over the frames after a zoom, and once took his scroll for a lost one (#140).
    @Test
    func `a scroll right after zooming stays where it went`() async throws {
      let window = try await TestWindow(files: ["square.svg": square(4000)])
      try await window.drawFrames()
      try await window.run("viewmaster.setZoom(60); scrollTo(300, 500); setTimeout(() => { window.settled = true }, 200)")
      try await window.waitForPage("window.settled && `${scrollX}, ${scrollY}`", toBe: "300, 500")
    }

    /// macOS 26 does this with an SVG as soon as it's laid out; later ones don't, so the page is made to.
    @Test
    func `one that takes the size it's drawn at for its own still zooms to the size asked for`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "square.svg": square(4000)])
      let scripts = try #require(window.finder.script.page).configuration.userContentController

      scripts.addUserScript(WKUserScript(
        source: """
          for (const [own, side] of [["naturalWidth", "width"], ["naturalHeight", "height"]]) {
            const real = Object.getOwnPropertyDescriptor(HTMLImageElement.prototype, own).get;
            Object.defineProperty(HTMLImageElement.prototype, own, { get() {
              return real.call(this) && (Math.floor(this.getBoundingClientRect()[side]) || real.call(this));
            } });
          }
          """,
        injectionTime: .atDocumentStart,
        forMainFrameOnly: true,
      ))

      try await window.select("square.svg")
      _ = try await zoomIn(window)
    }

    @Test
    func `a smaller window shrinks it to fit`() async throws {
      let window = try await TestWindow(files: ["square.svg": square(4000)])
      try await window.run("window.before = \(Self.width)")
      window.window.setContentSize(NSSize(width: 700, height: 400))
      try await window.waitForPage("\(Self.width) < window.before", toBe: "true")
    }

    /// A test can't move a window to another screen, so the page is told it has moved.
    @Test
    func `a bitmap is drawn at its own pixels on another screen`() async throws {
      let window = try await TestWindow(files: ["note.md": "# Note", "square.svg": square(100)])
      let scripts = try #require(window.finder.script.page).configuration.userContentController

      scripts.addUserScript(WKUserScript(
        source: """
          const real = window.matchMedia.bind(window);
          window.matchMedia = (query) => query.includes("resolution")
            ? { addEventListener: (_, didLeave) => { window.leaveScreen = didLeave } } : real(query);
          """,
        injectionTime: .atDocumentStart,
        forMainFrameOnly: true,
      ))

      try await window.select("square.svg")
      try await window.run("document.querySelector('.viewmaster-picture').setAttribute('data-pixels', '')")
      try await window.run("Object.defineProperty(window, 'devicePixelRatio', { value: 4 }); window.leaveScreen()")
      try await window.waitForPage(Self.width, toBe: "25")
    }

    @Test
    func `one saved again is drawn anew`() async throws {
      let window = try await TestWindow(files: ["square.svg": square(100)])
      try window.save(square(50), to: "square.svg")
      try await window.waitForPage(Self.width, toBe: "50")
    }

    // MARK: Private

    private static let width = "document.querySelector('.viewmaster-picture').getBoundingClientRect().width"

    /// The point of the picture in the middle of the screen, as shares of its width and height.
    private static let middle = """
      (({ left, top, width, height }) => [(innerWidth / 2 - left) / width, (innerHeight / 2 - top) / height])\
      (document.querySelector('.viewmaster-picture').getBoundingClientRect())
      """

    /// Zooms the 4000-point square in a step, and gives back the percentage once it's drawn at it.
    private func zoomIn(_ window: TestWindow) async throws -> Double {
      let before = window.model.zoom

      // The next step goes from the size the page last said it drew, which can take a moment to come.
      try await window.wait {
        window.model.resize(.step(.bigger))
        return window.model.zoom != before
      }

      let percent = try #require(window.model.zoom.argument as? Double)
      try await window.waitForPage(
        """
        ((picture) => Math.abs(\(Self.width) - \(percent * 40)) < 0.1 ? "drawn" : `\(percent)% is \(percent * 40) wide; \
        drawn ${\(Self.width)}, asked for ${picture.style.cssText}, styled ${getComputedStyle(picture).width}, \
        its own size ${picture.naturalWidth}, loaded ${picture.complete}, class ${picture.className}`)\
        (document.querySelector('.viewmaster-picture'))
        """,
        toBe: "drawn",
      )

      return percent
    }

    private func square(_ side: Int) -> String {
      """
      <svg xmlns="http://www.w3.org/2000/svg" width="\(side)" height="\(side)"><rect width="100%" height="100%"/></svg>
      """
    }

  }

  @MainActor
  struct Places {

    // MARK: Internal

    @Test
    func `a note saved again changes where it is`() async throws {
      let window = try await TestWindow(files: ["note.md": long])
      try await window.run("scrollTo(0, 1000)")
      try window.save("# Changed\n\n" + long, to: "note.md")
      try await window.waitForPage("document.querySelector('h1')?.textContent + scrollY", toBe: "Changed1000")
    }

    @Test
    func `where scrolling stops is remembered`() async throws {
      let window = try await TestWindow(files: ["note.md": long])
      try await window.run("scrollTo(0, 1000)")
      try await window.wait { window.model.state.place?.offset(for: window.model.shownItem)?.down == 1000 }
    }

    @Test
    func `bigger text keeps what's being read on the screen`() async throws {
      let window = try await TestWindow(files: ["note.md": long])
      try await window.drawFrames()
      try await window.run("window.read = document.querySelectorAll('p')[40]; window.read.scrollIntoView()")
      try await window.run("window.before = window.read.getBoundingClientRect().top; viewmaster.setTextSize(200)")
      try await window.waitForPage("Math.abs(window.read.getBoundingClientRect().top - window.before) < 40", toBe: "true")
    }

    /// WebKit once lost the scroll made right after a change of size (spec 005, research). It's made to here.
    @Test
    func `a scroll lost as the text gets bigger is made again`() async throws {
      let window = try await TestWindow(files: ["note.md": long])
      try await window.run("window.read = document.querySelectorAll('p')[40]; window.read.scrollIntoView()")
      try await window.drawFrames()
      try await window.run("const real = window.scrollBy; window.scrollBy = () => { window.scrollBy = real }")
      try await window.run("window.before = window.read.getBoundingClientRect().top; viewmaster.setTextSize(200)")
      try await window.waitForPage("Math.abs(window.read.getBoundingClientRect().top - window.before) < 40", toBe: "true")
    }

    @Test
    func `bigger text keeps the match found on the screen`() async throws {
      let window = try await TestWindow(files: ["note.md": long + "\n\nneedle\n\n" + long])
      try await window.drawFrames()
      try await window.find("needle")
      try await window.run("viewmaster.setTextSize(200)")
      try await window.waitForPage("viewmasterFind.currentOnScreen() !== null", toBe: "true")
    }

    @Test
    func `bigger text keeps a picture that fills the screen`() async throws {
      let window = try await TestWindow()
      try await window.run("""
        viewmaster.update('<p>Above</p><svg></svg><img style="width: 3000px; height: 6000px; max-width: none" src="data:image/svg+xml,\
        <svg xmlns=%22http://www.w3.org/2000/svg%22 width=%2230%22 height=%2260%22/>">')
        """)

      try await window.waitForPage("document.querySelector('img')?.complete", toBe: "true")
      try await window.drawFrames()
      try await window.run("scrollTo(0, 2000); window.before = document.querySelector('img').getBoundingClientRect().top")
      try await window.run("viewmaster.setTextSize(300)")

      try await window.waitForPage(
        "Math.abs(document.querySelector('img').getBoundingClientRect().top - window.before) < 3",
        toBe: "true",
      )
    }

    @Test
    func `a place read at another size is found again at this one`() async throws {
      let window = try await TestWindow(files: ["note.md": long])
      try await window.run("viewmaster.start({ down: 1000, across: 0, size: 100, showing: 200, zoom: 'automatic' })")
      try await window.waitForPage("scrollY > 1500", toBe: "true")
    }

    // MARK: Private

    private let long = (1...200).lazy.map { "Paragraph \($0)" }.joined(separator: "\n\n")

  }

  @MainActor
  struct Links {
    @Test
    func `one to a file on this Mac is followed`() async throws {
      let window = try await TestWindow(files: ["note.md": "[Gone](file:///nowhere/gone.md)"])
      try await window.clickLink("Gone")
      try await window.waitForStatus("Can’t find “/nowhere/gone.md”")
    }

    @Test
    func `the pointer leaving the page leaves its link`() async throws {
      let window = try await TestWindow(files: ["note.md": "[Other](other.md)", "other.md": "# Other"])
      try await window.pointAtLink("Other")
      try await window.waitForStatus("other.md")
      try await window.run("document.documentElement.dispatchEvent(new MouseEvent('mouseleave'))")
      try await window.wait { !window.window.statusBarTexts.contains("other.md") }
    }
  }

}
