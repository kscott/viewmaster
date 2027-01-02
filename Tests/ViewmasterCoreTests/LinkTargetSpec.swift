import Foundation
import Testing
@testable import ViewmasterCore

enum LinkTargetSpec {

  // MARK: Internal

  struct OtherApps {
    @Test(arguments: [
      "https://example.com/film",
      "http://example.com",
      "mailto:ken@example.com",
      "tel:5551234",
      "obsidian://open",
    ])
    func `a link that isn't to a file is handed to the Mac`(address: String) throws {
      let notes = try TemporaryFolder()
      let link = try #require(URL(string: address))

      #expect(LinkTarget(link: link, page: page(in: notes.url), root: notes.url, reader: FolderReader()) == .openInApp(link))
    }

    @Test
    func `a file Viewmaster can't show opens in its app`() throws {
      let notes = try TemporaryFolder()
      try notes.file("budget.xlsx")

      #expect(try target("budget.xlsx", in: notes) == .openInApp(listed("budget.xlsx", in: notes)))
    }

    @Test
    func `a link to a page of a PDF shows the PDF at that page`() throws {
      let notes = try TemporaryFolder()
      try notes.file("bill.pdf")

      #expect(try target("bill.pdf#page=3", in: notes) == .show(item: listed("bill.pdf", in: notes), heading: "page=3"))
    }

    @Test
    func `a program is shown in Finder`() throws {
      let notes = try TemporaryFolder()
      let tool = try notes.data("tool", Data([0xCF, 0xFA, 0xED, 0xFE, 0x00]))
      try FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: tool.path)

      #expect(try target("tool", in: notes) == .showInFinder(listed("tool", in: notes)))
    }

    @Test
    func `an app inside the open folder is shown in Finder, not as a folder`() throws {
      let notes = try TemporaryFolder()
      try notes.folder("Reader.app")

      #expect(try target("Reader.app", in: notes) == .showInFinder(listed("Reader.app", in: notes)))
    }
  }

  struct GitsOwn {
    @Test(arguments: [".git", ".git/config"])
    func `a link to git's own goes nowhere`(address: String) throws {
      let notes = try TemporaryFolder()
      try notes.file(".git/config")

      #expect(try target(address, in: notes) == .gitFile)
    }
  }

  struct InThePage {
    @Test
    func `a footnote link goes to the footnote`() throws {
      #expect(try target("#fn1", in: TemporaryFolder()) == .heading(id: "fn1"))
    }

    @Test
    func `an encoded heading ID is decoded`() throws {
      #expect(try target("#caf%C3%A9", in: TemporaryFolder()) == .heading(id: "café"))
    }

    @Test
    func `an empty heading is the top`() throws {
      #expect(try target("#", in: TemporaryFolder()) == .top)
    }

    @Test
    func `a link to the note showing goes to its top`() throws {
      let notes = try TemporaryFolder()
      try notes.file("page.md")

      #expect(try target("page.md", in: notes) == .top)
    }

    @Test
    func `a link to a heading in the note showing, by its name, goes to the heading`() throws {
      let notes = try TemporaryFolder()
      try notes.file("page.md")

      #expect(try target("page.md#ports", in: notes) == .heading(id: "ports"))
    }
  }

  struct InTheOpenFolder {
    @Test
    func `a note is shown`() throws {
      let notes = try TemporaryFolder()
      let plan = try notes.file("Projects/plan.md")

      #expect(try target("Projects/plan.md", in: notes) == .show(item: plan, heading: nil))
    }

    /// "bias to viewmaster capabilities" (Ken, 2026-12-26).
    @Test(arguments: ["App.swift", "run.sh", "films.csv", "LICENSE"])
    func `any file Viewmaster can show is shown, a script included`(name: String) throws {
      let notes = try TemporaryFolder()
      let file = try notes.file(name, "text")

      #expect(try target(name, in: notes) == .show(item: file, heading: nil))
    }

    @Test
    func `a note is shown at the heading the link names`() throws {
      let notes = try TemporaryFolder()
      let plan = try notes.file("plan.md")

      #expect(try target("plan.md#next-steps", in: notes) == .show(item: plan, heading: "next-steps"))
    }

    @Test
    func `a note with spaces, accents and a percent sign in its name is found`() throws {
      let notes = try TemporaryFolder()
      let plan = try notes.file("Café 50% plan.md")

      #expect(try target("Caf%C3%A9%2050%25%20plan.md", in: notes) == .show(item: plan, heading: nil))
    }

    @Test
    func `a note with a question mark in its name is found when the link has it plain`() throws {
      let notes = try TemporaryFolder()
      let why = try notes.file("why?.md")

      #expect(try target("why?.md", in: notes) == .show(item: why, heading: nil))
    }

    @Test
    func `a link in other capitals shows the note as the sidebar lists it`() throws {
      let notes = try TemporaryFolder()
      let plan = try notes.file("Projects/plan.md")

      #expect(try target("projects/Plan.md", in: notes) == .show(item: plan, heading: nil))
    }

    @Test
    func `a hidden note is shown`() throws {
      let notes = try TemporaryFolder()
      let draft = try notes.file(".drafts/plan.md")

      #expect(try target(".drafts/plan.md", in: notes) == .show(item: draft, heading: nil))
    }

    @Test
    func `a folder is shown`() throws {
      let notes = try TemporaryFolder()
      let projects = try notes.folder("Projects")

      #expect(try target("Projects", in: notes) == .show(item: projects, heading: nil))
    }

    @Test
    func `the opened folder itself is shown with nothing selected`() throws {
      let notes = try TemporaryFolder()

      #expect(try target("./", in: notes) == .show(item: nil, heading: nil))
    }

    @Test
    func `a full path to a note in the open folder shows it here`() throws {
      let notes = try TemporaryFolder()
      let plan = try notes.file("plan.md")

      #expect(try target(plan.absoluteString, in: notes) == .show(item: plan, heading: nil))
    }
  }

  struct OutsideTheOpenFolder {
    @Test
    func `a note opens a window on its own folder, showing it`() throws {
      let folder = try TemporaryFolder()
      try folder.folder("Notes")
      try folder.file("Archive/old.md")

      let expected = LinkTarget.newWindow(
        folder: listed("Archive/old.md", in: folder).deletingLastPathComponent(),
        selection: listed("Archive/old.md", in: folder),
        heading: "ports",
      )

      #expect(try target("../Archive/old.md#ports", in: folder, opened: "Notes") == expected)
    }

    @Test
    func `a file in a git project opens a window on the project`() throws {
      let folder = try TemporaryFolder()
      try folder.folder("Notes")
      try folder.folder("app/.git")
      try folder.file("app/docs/spec.md")

      let expected = LinkTarget.newWindow(
        folder: listed("app", in: folder),
        selection: listed("app/docs/spec.md", in: folder),
        heading: nil,
      )

      #expect(try target("../app/docs/spec.md", in: folder, opened: "Notes") == expected)
    }

    @Test
    func `a folder opens a window on itself`() throws {
      let folder = try TemporaryFolder()
      try folder.folder("Notes")
      try folder.folder("Archive")

      let expected = LinkTarget.newWindow(folder: listed("Archive", in: folder), selection: nil, heading: nil)

      #expect(try target("../Archive", in: folder, opened: "Notes") == expected)
    }
  }

  struct Missing {
    @Test
    func `a file that isn't there is missing`() throws {
      let notes = try TemporaryFolder()

      #expect(try target("Projects/gone.md", in: notes) == .missing(notes.url.appendingPathComponent("Projects/gone.md")))
    }

    @Test
    func `a missing file is named without the heading the link names`() throws {
      let notes = try TemporaryFolder()

      #expect(try target("gone.md#ports", in: notes) == .missing(notes.url.appendingPathComponent("gone.md")))
    }
  }

  // MARK: Private

  /// The note the links are in.
  private static func page(in root: URL) -> URL {
    root.appendingPathComponent("page.md")
  }

  /// What `address` leads to from `page.md` in the opened folder, resolved as the page resolves it.
  private static func target(
    _ address: String,
    in folder: @autoclosure () throws -> TemporaryFolder,
    opened: String = "",
  ) throws -> LinkTarget {
    let folder = try folder()
    let root = opened.isEmpty ? folder.url : folder.url.appendingPathComponent(opened, isDirectory: true)
    let page = page(in: root)
    let base = PageAddress.address(of: page.deletingLastPathComponent())
    let link = try #require(URL(string: address, relativeTo: base)?.absoluteURL)
    return LinkTarget(link: link, page: page, root: root, reader: FolderReader())
  }

  /// The item as `FolderReader.facts` spells it.
  private static func listed(_ path: String, in folder: TemporaryFolder) -> URL {
    folder.url.standardizedFileURL.appendingPathComponent(path)
  }

}
