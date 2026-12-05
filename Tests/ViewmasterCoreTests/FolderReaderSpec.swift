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
