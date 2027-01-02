import Foundation
import Testing
@testable import ViewmasterCore

enum StatusLineSpec {

  // MARK: Internal

  struct Links {
    @Test
    func `a web link says its address`() throws {
      #expect(try pointing(at: "https://example.com/film") == "https://example.com/film")
    }

    @Test
    func `a link to a note says its path from the opened folder`() throws {
      #expect(try pointing(at: "viewmaster-file:///Users/ken/Notes/work/My%20plan.md") == "work/My plan.md")
    }

    @Test
    func `a link to a heading in another note names both`() throws {
      #expect(try pointing(at: "viewmaster-file:///Users/ken/Notes/work/plan.md#ports") == "work/plan.md#ports")
    }

    @Test
    func `a link to a heading in this note names this note`() throws {
      #expect(try pointing(at: "viewmaster-file:///Users/ken/Notes/#ports") == "page.md#ports")
    }

    @Test
    func `a link to a heading in an HTML file names the file, wherever it is`() throws {
      let page = URL(fileURLWithPath: "/Users/ken/Notes/site/page.html")
      let link = try #require(URL(string: "#ports", relativeTo: page)?.absoluteURL)

      #expect(StatusLine(root: root, page: page, pointingAt: link, message: nil, home: home)?.text == "page.html#ports")
    }

    @Test
    func `a link to a place in the PDF showing says which page`() {
      let page = URL(fileURLWithPath: "/Users/ken/Notes/work/manual.pdf")
      let link = PDFClick.page(PDFPlace(page: 11, down: 500)).link(in: page)

      #expect(StatusLine(root: root, page: page, pointingAt: link, message: nil, home: home)?.text == "Page 12")
    }

    @Test
    func `a link from a note to a page of a PDF names the PDF`() throws {
      #expect(try pointing(at: "viewmaster-file:///Users/ken/Notes/manual.pdf#page=12") == "manual.pdf#page=12")
    }

    @Test
    func `a link to the opened folder names it`() throws {
      #expect(try pointing(at: "viewmaster-file:///Users/ken/Notes/") == "Notes")
    }

    @Test
    func `a link elsewhere at home starts from home`() throws {
      #expect(try pointing(at: "file:///Users/ken/dev/README.md") == "~/dev/README.md")
    }

    @Test
    func `a link outside home says the whole path`() throws {
      #expect(try pointing(at: "file:///opt/tools/README.md") == "/opt/tools/README.md")
    }
  }

  struct Messages {
    @Test
    func `with no link and no message there's nothing to say`() {
      #expect(StatusLine(root: root, page: nil, pointingAt: nil, message: nil, home: home) == nil)
    }

    @Test
    func `a message comes before the link he's still pointing at`() throws {
      let link = try #require(URL(string: "https://example.com"))
      let line = StatusLine(root: root, page: nil, pointingAt: link, message: "Can’t find “gone.md”", home: home)

      #expect(line?.text == "Can’t find “gone.md”")
    }

    @Test
    func `a missing file is named by its path`() {
      let gone = root.appendingPathComponent("work/gone.md")

      #expect(StatusLine.missing(gone, root: root, home: home) == "Can’t find “work/gone.md”")
    }

    @Test
    func `a missing file is named by its path in a folder under private too`() throws {
      let folder = try TemporaryFolder()
      let root = URL(fileURLWithPath: "/private" + folder.url.path, isDirectory: true)
      let gone = root.appendingPathComponent("gone.md")

      #expect(StatusLine.missing(gone, root: root, home: home) == "Can’t find “gone.md”")
    }

    @Test
    func `a file no app opens is named`() {
      #expect(StatusLine.noApp(for: root.appendingPathComponent("work/reel.xyz")) == "No app opens “reel.xyz”")
    }

    @Test
    func `a link no app opens says its address`() throws {
      let link = try #require(URL(string: "obsidian://open"))

      #expect(StatusLine.noApp(for: link) == "No app opens “obsidian://open”")
    }
  }

  // MARK: Private

  private static let home = URL(fileURLWithPath: "/Users/ken", isDirectory: true)
  private static let root = URL(fileURLWithPath: "/Users/ken/Notes", isDirectory: true)

  /// What the bar says while he points at a link in the opened folder's `page.md`.
  private static func pointing(at address: String) throws -> String? {
    let link = try #require(URL(string: address))
    let page = root.appendingPathComponent("page.md")
    return StatusLine(root: root, page: page, pointingAt: link, message: nil, home: home)?.text
  }

}
