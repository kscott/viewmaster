import Foundation
import Testing
@testable import ViewmasterCore

enum StatusLineSpec {

  // MARK: Internal

  struct Path {
    @Test
    func `with nothing selected the path is the opened folder`() {
      #expect(line() == .path([.init(name: "Notes", url: root, kind: .folder)]))
    }

    @Test
    func `the path names every folder down to a note`() {
      #expect(names(line(showing: "work/projects/plan.md")) == ["Notes", "work", "projects", "plan.md"])
    }

    @Test
    func `each folder in the path leads to that folder`() {
      #expect(parts(line(showing: "work/projects/plan.md")).map(\.url.path) == [
        "/Users/ken/Notes",
        "/Users/ken/Notes/work",
        "/Users/ken/Notes/work/projects",
        "/Users/ken/Notes/work/projects/plan.md",
      ])
    }

    @Test
    func `the path ends with what kind of thing is showing`() {
      #expect(parts(line(showing: "work/plan.md")).map(\.kind) == [.folder, .folder, .file(.markdown)])
    }
  }

  struct Links {
    @Test
    func `a web link says its address`() throws {
      #expect(try pointing(at: "https://example.com/film") == .link("https://example.com/film"))
    }

    @Test
    func `a link to a note says its path from the opened folder`() throws {
      #expect(try pointing(at: "viewmaster-file:///Users/ken/Notes/work/My%20plan.md") == .link("work/My plan.md"))
    }

    @Test
    func `a link to a heading in another note names both`() throws {
      #expect(try pointing(at: "viewmaster-file:///Users/ken/Notes/work/plan.md#ports") == .link("work/plan.md#ports"))
    }

    @Test
    func `a link to a heading in this note names this note`() throws {
      #expect(try pointing(at: "viewmaster-file:///Users/ken/Notes/#ports") == .link("page.md#ports"))
    }

    @Test
    func `a link to the opened folder names it`() throws {
      #expect(try pointing(at: "viewmaster-file:///Users/ken/Notes/") == .link("Notes"))
    }

    @Test
    func `a link elsewhere at home starts from home`() throws {
      #expect(try pointing(at: "file:///Users/ken/dev/README.md") == .link("~/dev/README.md"))
    }

    @Test
    func `a link outside home says the whole path`() throws {
      #expect(try pointing(at: "file:///opt/tools/README.md") == .link("/opt/tools/README.md"))
    }
  }

  struct Messages {
    @Test
    func `a message comes before the link he's still pointing at`() throws {
      let link = try #require(URL(string: "https://example.com"))
      let line = StatusLine(root: root, item: nil, page: nil, pointingAt: link, message: "Can’t find “gone.md”", home: home)

      #expect(line == .message("Can’t find “gone.md”"))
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

  private static func line(showing path: String? = nil) -> StatusLine {
    let item = path.map { path in
      let url = root.appendingPathComponent(path)
      return FolderItem(entry: FolderEntry(url: url, isFolder: false, resolvedURL: url))
    }

    return StatusLine(root: root, item: item, page: nil, pointingAt: nil, message: nil, home: home)
  }

  /// What the bar says while he points at a link in the opened folder's `page.md`.
  private static func pointing(at address: String) throws -> StatusLine {
    let link = try #require(URL(string: address))
    let page = root.appendingPathComponent("page.md")
    return StatusLine(root: root, item: nil, page: page, pointingAt: link, message: nil, home: home)
  }

  private static func parts(_ line: StatusLine) -> [StatusLine.PathPart] {
    switch line {
    case .path(let parts): parts
    case .link,
         .message: []
    }
  }

  private static func names(_ line: StatusLine) -> [String] {
    parts(line).map(\.name)
  }

}
