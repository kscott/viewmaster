import Foundation
import Testing
import ViewmasterCore
import WebKit
@testable import ViewmasterApp

/// An HTML file someone else made, whose script tries to get at other files, at the app, and somewhere else
/// (spec 011, FR-004 to FR-006). Each way of reading a file is also tried with WebKit's protection off, where
/// it has to work, or the test would prove nothing.
@Suite(.oneAtATime)
struct HostilePageSpec {

  // MARK: Internal

  @MainActor
  struct Reading {
    @Test(arguments: attacks)
    func `a page's script can't read another file`(attack: Attack) async throws {
      let pane = try await QuietPane(files: HostilePageSpec.files)
      try HostilePageSpec.addPicture(to: pane.folder)
      let answer = try await HostilePageSpec.answer(to: attack, in: pane.page)
      #expect(!answer.contains("swordfish"))
    }

    @Test(arguments: attacks)
    func `with the protection off it could`(attack: Attack) async throws {
      let folder = try TestFolder(files: HostilePageSpec.files)
      try HostilePageSpec.addPicture(to: folder)
      let configuration = WKWebViewConfiguration()
      configuration.preferences.setValue(true, forKey: "allowFileAccessFromFileURLs")
      configuration.setValue(true, forKey: "allowUniversalAccessFromFileURLs")

      let page = WKWebView(frame: NSRect(x: 0, y: 0, width: 800, height: 600), configuration: configuration)
      page.loadFileURL(folder.file("page.html"), allowingReadAccessTo: URL(filePath: "/"))

      // The blank page a web view starts with is complete too.
      let isLoaded = "document.title === 'Page' && document.readyState === 'complete'"
      try await Wait.until { try await page.evaluateJavaScript(isLoaded) as? Bool == true }

      // Not every version of WebKit can import text, and one that can't has nothing to protect.
      let answer = try await HostilePageSpec.answer(to: attack, in: page)
      #expect(
        answer.contains("swordfish") || answer.contains("Import attribute type \"text\" is not valid"),
        "The page answered: \(answer)",
      )
    }
  }

  @MainActor
  struct ReachingTheApp {
    @Test(arguments: ["window.viewmaster", "window.viewmasterFind", "window.webkit?.messageHandlers?.viewmasterFileLink"])
    func `a page finds nothing of the app's`(name: String) async throws {
      let pane = try await QuietPane(files: HostilePageSpec.files)
      #expect(try await pane.ask("typeof \(name)") == "undefined")
    }

    @Test
    func `the app's own file scheme gives a page nothing`() async throws {
      let pane = try await QuietPane(files: HostilePageSpec.files)
      let secret = PageAddress.address(of: pane.folder.file("secret.txt")).absoluteString
      let attack = Attack(name: "the app's scheme", script: "return await (await fetch('\(secret)')).text()")
      #expect(try await !HostilePageSpec.answer(to: attack, in: pane.page).contains("swordfish"))
    }
  }

  @MainActor
  struct GoingSomewhere {
    @Test(arguments: [
      "location = 'other.html'",
      "location.replace('https://example.com/')",
      "document.links[0].click()",
      "document.forms[0].submit()",
      "window.open('other.html')",
      "document.head.insertAdjacentHTML('beforeend', '<meta http-equiv=refresh content=\"0;url=other.html\">')",
      "document.links[0].dispatchEvent(new MouseEvent('click', { bubbles: true, cancelable: true }))",
    ])
    func `a page can't take the window anywhere by itself`(move: String) async throws {
      let pane = try await QuietPane(files: HostilePageSpec.files)
      try await pane.run(move)
      try await pane.settle()
      #expect([pane.shownName, pane.model.selectedItem?.name] == ["page.html", "page.html"] && pane.opened.isEmpty)
    }

    @Test
    func `his click does, through the same script`() async throws {
      let pane = try await QuietPane(files: [
        "page.html": "<button onclick=\"location = 'other.html'\">Go</button>",
        "other.html": "<p>Other",
      ])

      try await pane.page.click("Go")
      try await pane.waitToShow("other.html")
    }

    @Test
    func `a form that sends something goes nowhere, though he clicked`() async throws {
      let form = "<form method=post action=\"https://example.com/\"><button>Send</button></form>"
      let pane = try await QuietPane(files: ["page.html": form])
      try await pane.page.click("Send")
      try await pane.settle()
      #expect(pane.shownName == "page.html" && pane.opened.isEmpty)
    }
  }

  /// One way of reading a file: the body of a function that gives back what it read.
  struct Attack: CustomTestStringConvertible, Sendable {
    let name: String
    let script: String

    var testDescription: String {
      name
    }
  }

  // MARK: Private

  private static let files: KeyValuePairs = [
    "page.html": "<!doctype html><title>Page</title><a href=\"other.html\">Other</a><form action=\"other.html\"></form>",
    "other.html": "<p>Other",
    "secret.txt": "swordfish",
    "secret.js": "swordfish",
    "secret.html": "<p>swordfish",
    "secret.json": "{ \"word\": \"swordfish\" }",
    "secret.css": ".swordfish { color: red }",
  ]

  /// A PNG of one pixel, colored #123456.
  private static let picture = """
    iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGMQMgkDAAD4AJ3MaiF4AAAAAElFTkSuQmCC
    """

  private static let attacks = [
    Attack(name: "fetch", script: "return await (await fetch('secret.txt')).text()"),
    Attack(name: "a request", script: """
      return await new Promise((done) => {
        const request = new XMLHttpRequest();
        request.onloadend = () => done(request.responseText);
        request.open("GET", "secret.json");
        request.send();
      })
      """),
    Attack(name: "a worker", script: """
      const address = new URL("secret.txt", location).href;
      const code = `fetch("${address}").then((it) => it.text()).then(postMessage, () => postMessage("blocked"))`;
      const worker = new Worker(URL.createObjectURL(new Blob([code])));
      return await new Promise((done) => {
        worker.onmessage = (event) => done(event.data);
        worker.onerror = () => done("blocked");
      })
      """),
    Attack(
      name: "a module",
      script: "return (await import(new URL('secret.json', location), { with: { type: 'json' } })).default.word",
    ),
    Attack(
      name: "a module of text",
      script: "return (await import(new URL('secret.txt', location), { with: { type: 'text' } })).default",
    ),
    Attack(
      name: "a script's text",
      script: "return (await import(new URL('secret.js', location), { with: { type: 'text' } })).default",
    ),
    Attack(name: "a frame", script: """
      const frame = document.createElement("iframe");
      frame.src = "secret.html";
      const loaded = new Promise((done) => { frame.onload = done; });
      document.body.append(frame);
      await loaded;
      return frame.contentDocument.body.textContent
      """),
    Attack(name: "a picture's pixels", script: """
      const picture = new Image();
      const loaded = new Promise((done) => { picture.onload = done; });
      picture.src = "secret.png";
      await loaded;
      const canvas = document.createElement("canvas");
      canvas.getContext("2d").drawImage(picture, 0, 0);
      // Being given any pixels at all is the way in; their exact color depends on the Mac.
      return `swordfish ${canvas.getContext("2d").getImageData(0, 0, 1, 1).data}`
      """),
    Attack(name: "a stylesheet's rules", script: """
      const link = document.createElement("link");
      link.rel = "stylesheet";
      link.href = "secret.css";
      const loaded = new Promise((done) => { link.onload = done; });
      document.head.append(link);
      await loaded;
      return link.sheet.cssRules[0].cssText
      """),
    Attack(name: "a script's error", script: """
      const script = document.createElement("script");
      script.src = "secret.js";
      const failed = new Promise((done) => { window.onerror = (message) => done(message); });
      document.head.append(script);
      return await failed
      """),
  ]

  private static func addPicture(to folder: TestFolder) throws {
    try #require(Data(base64Encoded: picture)).write(to: folder.file("secret.png"))
  }

  /// What the attack got, or what stopped it. Run as the page's own script.
  @MainActor
  private static func answer(to attack: Attack, in page: WKWebView) async throws -> String {
    try #require(await page.evaluateJavaScript("document.title") as? String == "Page")
    let script = "try { return String(await (async () => { \(attack.script) })()) } catch (error) { return `blocked: ${error}` }"
    let answer = try await page.callAsyncJavaScript(script, contentWorld: .page)
    return try #require(answer as? String)
  }

}
