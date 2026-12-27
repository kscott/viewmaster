import Foundation
import Testing
@testable import ViewmasterCore

enum FolderReaderSpec {
  struct Entries {
    @Test
    func `every item in the folder is listed, hidden ones included`() throws {
      let folder = try TemporaryFolder()
      try folder.file("plan.md")
      try folder.file(".DS_Store")
      try folder.folder("projects")

      let names = try FolderReader().entries(in: folder.url).map(\.name)

      #expect(Set(names) == ["plan.md", ".DS_Store", "projects"])
    }

    @Test
    func `a subfolder is reported as a folder`() throws {
      let folder = try TemporaryFolder()
      try folder.folder("projects")

      let entry = try #require(try FolderReader().entries(in: folder.url).first)

      #expect(entry.isFolder)
    }

    @Test
    func `a symlink to a folder is a folder resolved to its target`() throws {
      let folder = try TemporaryFolder()
      let target = try folder.folder("real")
      try folder.symlink("alias", to: target)

      let entries = try FolderReader().entries(in: folder.url)
      let alias = try #require(entries.first { $0.name == "alias" })

      #expect(alias.isFolder && alias.resolvedURL == target.resolvingSymlinksInPath())
    }

    @Test
    func `a symlink is reported as a link`() throws {
      let folder = try TemporaryFolder()
      let target = try folder.file("plan.md")
      try folder.symlink("shortcut.md", to: target)

      let entries = try FolderReader().entries(in: folder.url)
      let link = try #require(entries.first { $0.name == "shortcut.md" })

      #expect(link.isLink)
    }

    @Test
    func `an item that isn't a symlink isn't a link, even under a linked path`() throws {
      let folder = try TemporaryFolder()
      try folder.file("plan.md")

      let entry = try #require(try FolderReader().entries(in: folder.url).first)

      #expect(!entry.isLink)
    }

    @Test
    func `a folder that isn't there says it's no longer there`() throws {
      let folder = try TemporaryFolder()
      let gone = folder.url.appendingPathComponent("gone")

      #expect(throws: FolderReadError(itemName: "gone", cause: .missing)) {
        try FolderReader().entries(in: gone)
      }
    }

    @Test
    func `a folder without read permission says permission was denied`() throws {
      let folder = try TemporaryFolder()
      let locked = try folder.folder("locked")
      try FileManager.default.setAttributes([.posixPermissions: 0o000], ofItemAtPath: locked.path)
      defer { try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: locked.path) }

      #expect(throws: FolderReadError(itemName: "locked", cause: .permissionDenied)) {
        try FolderReader().entries(in: locked)
      }
    }
  }

  struct Sizes {
    @Test
    func `a file's size is its bytes, a symlink's its target's`() throws {
      let folder = try TemporaryFolder()
      let link = try folder.symlink("link.txt", to: try folder.file("film.txt", "Heat"))

      #expect(try FolderReader().size(of: link) == 4)
    }

    @Test
    func `a file that isn't there has no size`() throws {
      let folder = try TemporaryFolder()

      #expect(throws: FolderReadError(itemName: "gone.txt", cause: .missing)) {
        try FolderReader().size(of: folder.url.appendingPathComponent("gone.txt"))
      }
    }
  }

  struct Versions {
    @Test
    func `a file that hasn't been saved keeps its version`() throws {
      let folder = try TemporaryFolder()
      let file = try folder.file("film.txt", "Heat")

      #expect(try FolderReader().version(of: file) == FolderReader().version(of: file))
    }

    @Test
    func `a file saved at another time is another version`() throws {
      let folder = try TemporaryFolder()
      let file = try folder.file("film.txt", "Heat")
      let before = try FolderReader().version(of: file)
      try FileManager.default.setAttributes([.modificationDate: Date(timeIntervalSince1970: 0)], ofItemAtPath: file.path)

      #expect(try FolderReader().version(of: file) != before)
    }

    @Test
    func `a file that isn't there has no version`() throws {
      let folder = try TemporaryFolder()

      #expect(throws: FolderReadError(itemName: "gone.txt", cause: .missing)) {
        try FolderReader().version(of: folder.url.appendingPathComponent("gone.txt"))
      }
    }
  }

  struct TextOrNot {
    @Test
    func `a file with a zero byte near its start isn't text`() throws {
      let folder = try TemporaryFolder()

      #expect(!FolderReader().holdsText(try folder.data("tool", Data([0x7F, 0x00]))))
    }

    @Test(arguments: ["", "café"])
    func `any other file is, an empty one included`(text: String) throws {
      let folder = try TemporaryFolder()

      #expect(FolderReader().holdsText(try folder.file("notes", text)))
    }

    @Test
    func `a file that can't be read counts as text, so reading it says why`() throws {
      let folder = try TemporaryFolder()

      #expect(FolderReader().holdsText(folder.url.appendingPathComponent("gone")))
    }
  }

  struct GitFolders {
    @Test
    func `the nearest git folder counts, not one further up`() throws {
      let folder = try TemporaryFolder()
      try folder.folder(".git")
      try folder.folder("vendor/apex/.git")
      let file = try folder.file("vendor/apex/src/apex.c")

      #expect(FolderReader().gitFolder(holding: file)?.path == folder.url.appendingPathComponent("vendor/apex").path)
    }

    @Test
    func `a worktree or a submodule counts, though its .git is a file`() throws {
      let folder = try TemporaryFolder()
      try folder.file("tree/.git", "gitdir: ../app/.git/worktrees/tree")
      let file = try folder.file("tree/README.md")

      #expect(FolderReader().gitFolder(holding: file)?.path == folder.url.appendingPathComponent("tree").path)
    }

    @Test
    func `a file in no git project has none`() throws {
      let folder = try TemporaryFolder()

      #expect(FolderReader().gitFolder(holding: try folder.file("Notes/plan.md")) == nil)
    }
  }

  struct SymlinkedFolders {
    @Test
    func `a symlinked folder's items are listed under the link`() throws {
      let folder = try TemporaryFolder()
      let elsewhere = try TemporaryFolder()
      try elsewhere.file("away.md")
      let link = try folder.symlink("link", to: elsewhere.url)

      let entries = try FolderReader().entries(in: link)

      #expect(entries.map(\.url) == [link.appendingPathComponent("away.md")])
    }
  }

  struct Facts {
    @Test
    func `nothing there means no facts`() throws {
      let folder = try TemporaryFolder()

      #expect(FolderReader().facts(at: folder.url.appendingPathComponent("gone.md")) == nil)
    }

    @Test
    func `a symlink that leads to nothing has no facts`() throws {
      let folder = try TemporaryFolder()
      let link = try folder.symlink("link.md", to: folder.url.appendingPathComponent("gone.md"))

      #expect(FolderReader().facts(at: link) == nil)
    }

    @Test
    func `names are spelled as they are on disk, whatever the capitals asked for`() throws {
      let folder = try TemporaryFolder()
      let plan = try folder.file("Projects/plan.md")

      let facts = FolderReader().facts(at: folder.url.appendingPathComponent("projects/PLAN.md"))

      #expect(facts?.url.path == plan.standardizedFileURL.path)
    }

    @Test
    func `a symlink keeps its own name and is what it leads to`() throws {
      let folder = try TemporaryFolder()
      let app = try folder.folder("Reader.app")
      let link = try folder.symlink("harmless.txt", to: app)

      let facts = FolderReader().facts(at: link)

      #expect(facts?.url.lastPathComponent == "harmless.txt" && facts?.kind == .runnable)
    }

    @Test
    func `a Finder alias is what it leads to`() throws {
      let folder = try TemporaryFolder()
      let script = try folder.file("run.sh", "#!/bin/sh")
      let alias = folder.url.appendingPathComponent("alias")
      let bookmark = try script.bookmarkData(options: .suitableForBookmarkFile)
      try URL.writeBookmarkData(bookmark, to: alias)

      #expect(FolderReader().facts(at: alias)?.kind == .runnable)
    }

    @Test
    func `a Finder alias that leads to nothing is just a file`() throws {
      let folder = try TemporaryFolder()
      let script = try folder.file("run.sh", "#!/bin/sh")
      let alias = folder.url.appendingPathComponent("alias")
      let bookmark = try script.bookmarkData(options: .suitableForBookmarkFile)
      try URL.writeBookmarkData(bookmark, to: alias)
      try FileManager.default.removeItem(at: script)

      #expect(FolderReader().facts(at: alias)?.kind == .other)
    }
  }

  struct Names {
    @Test
    func `the names lead from the folder down to the item`() throws {
      let folder = try TemporaryFolder()
      let plan = try folder.file("Projects/plan.md")

      #expect(FolderReader().names(from: folder.url, to: plan) == ["Projects", "plan.md"])
    }

    @Test
    func `a folder leads to itself by no names`() throws {
      let folder = try TemporaryFolder()

      #expect(FolderReader().names(from: folder.url, to: folder.url)?.isEmpty == true)
    }

    @Test
    func `an item outside the folder has no names`() throws {
      let folder = try TemporaryFolder()
      let inside = try folder.folder("Notes")
      let beside = try folder.file("Notes and more/plan.md")

      #expect(FolderReader().names(from: inside, to: beside) == nil)
    }

    @Test
    func `a folder opened through a symlink holds the items really in it`() throws {
      let folder = try TemporaryFolder()
      let real = try folder.folder("real")
      let plan = try folder.file("real/plan.md")
      let link = try folder.symlink("link", to: real)

      #expect(FolderReader().names(from: link, to: plan) == ["plan.md"])
    }

    @Test
    func `an item under a symlink in the folder is inside it, though it's really elsewhere`() throws {
      let folder = try TemporaryFolder()
      let elsewhere = try TemporaryFolder()
      try elsewhere.file("away.md")
      let link = try folder.symlink("link", to: elsewhere.url)

      let names = FolderReader().names(from: folder.url, to: link.appendingPathComponent("away.md"))

      #expect(names == ["link", "away.md"])
    }
  }

  struct Resolving {
    @Test
    func `a symlink resolves to the folder it points at`() throws {
      let folder = try TemporaryFolder()
      let target = try folder.folder("target")
      let link = try folder.symlink("link", to: target)

      #expect(FolderReader().resolvedURL(of: link).path == target.path)
    }

    @Test
    func `a symlink's canonical path is its target's real path`() throws {
      let folder = try TemporaryFolder()
      let target = try folder.folder("target")
      let link = try folder.symlink("link", to: target)
      let reader = FolderReader()

      #expect(reader.canonicalURL(of: link).path == reader.canonicalURL(of: target).path)
    }

    @Test
    func `a canonical path keeps the private prefix the file system reports`() throws {
      let folder = try TemporaryFolder()

      #expect(FolderReader().canonicalURL(of: folder.url).path.hasPrefix("/private/"))
    }

    @Test
    func `a path that doesn't exist is its own canonical path`() {
      let gone = URL(fileURLWithPath: "/no/such/place")

      #expect(FolderReader().canonicalURL(of: gone) == gone)
    }
  }

  struct Text {
    @Test
    func `a UTF-8 file's text is read as written`() throws {
      let folder = try TemporaryFolder()
      let file = try folder.file("plan.md", "# Plan — café")

      #expect(try FolderReader().text(of: file) == "# Plan — café")
    }

    @Test
    func `a file that isn't UTF-8 says so`() throws {
      let folder = try TemporaryFolder()
      let file = try folder.data("latin1.md", Data([0xFF, 0xFE, 0xFD]))

      #expect(throws: FolderReadError(itemName: "latin1.md", cause: .notText)) {
        try FolderReader().text(of: file)
      }
    }

    @Test
    func `reading a folder as text reports the system's reason`() throws {
      let folder = try TemporaryFolder()
      let subfolder = try folder.folder("projects")

      let error = try #require(throws: FolderReadError.self) {
        try FolderReader().text(of: subfolder)
      }

      #expect(error.itemName == "projects" && !error.reason.isEmpty)
    }
  }

  struct Reasons {
    @Test
    func `a missing item says it's no longer there`() {
      #expect(FolderReadError(itemName: "a", cause: .missing).reason == "It’s no longer there.")
    }

    @Test
    func `a permission problem says permission was denied`() {
      #expect(FolderReadError(itemName: "a", cause: .permissionDenied).reason == "Permission denied.")
    }

    @Test
    func `a file that isn't text says it isn't UTF-8`() {
      #expect(FolderReadError(itemName: "a", cause: .notText).reason == "It isn’t UTF-8 text.")
    }
  }
}
