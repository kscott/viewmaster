import Foundation
import Testing
@testable import ViewmasterCore

enum OpenDialogChoiceSpec {

  // MARK: Internal

  struct Folders {
    @Test
    func `a folder opens a window on itself, with nothing selected`() throws {
      let folder = try TemporaryFolder()
      let notes = try folder.folder("Notes")

      #expect(try paths(choosing: notes) == [listed(notes)])
    }

    @Test
    func `a Finder alias to a folder opens that folder`() throws {
      let folder = try TemporaryFolder()
      let notes = try folder.folder("Notes")
      let alias = try alias("Notes alias", to: notes, in: folder)

      #expect(try paths(choosing: alias) == [listed(notes)])
    }
  }

  struct Notes {
    /// Ken, 2026-12-01, hated a dialog that showed his notes grayed out.
    @Test
    func `a note opens a window on the folder holding it, with the note selected`() throws {
      let folder = try TemporaryFolder()
      let plan = try folder.file("Notes/plan.md")

      #expect(try paths(choosing: plan) == [listed(plan.deletingLastPathComponent()), listed(plan)])
    }

    @Test
    func `a Finder alias to a note opens the note where it really is`() throws {
      let folder = try TemporaryFolder()
      let plan = try folder.file("Notes/plan.md")
      let alias = try alias("Plan alias", to: plan, in: folder)

      #expect(try paths(choosing: alias) == [listed(plan.deletingLastPathComponent()), listed(plan)])
    }
  }

  struct TextFiles {
    @Test(arguments: ["App.swift", "budget.csv", "run.sh", "build-app", "LICENSE", "mockup.html", "bill.pdf"])
    func `any file Viewmaster shows can be chosen`(name: String) throws {
      let folder = try TemporaryFolder()
      let file = try folder.file(name, "text")

      #expect(try paths(choosing: file) == [listed(folder.url), listed(file)])
    }
  }

  struct Dimmed {
    @Test(arguments: ["budget.xlsx", "photo.dng"])
    func `a file Viewmaster doesn't show yet can't be chosen`(name: String) throws {
      let folder = try TemporaryFolder()
      let file = try folder.file(name)

      #expect(OpenDialogChoice.window(for: file, reader: FolderReader()) == nil)
    }

    @Test
    func `an app can't be chosen, though it's a folder on disk`() throws {
      let folder = try TemporaryFolder()
      let app = try folder.folder("Reader.app")

      #expect(OpenDialogChoice.window(for: app, reader: FolderReader()) == nil)
    }

    @Test(arguments: [".git", ".git/hooks", ".git/config"])
    func `git's own can't be chosen`(path: String) throws {
      let folder = try TemporaryFolder()
      try folder.folder(".git/hooks")
      try folder.file(".git/config")

      #expect(OpenDialogChoice.window(for: folder.url.appendingPathComponent(path), reader: FolderReader()) == nil)
    }

    @Test
    func `something that's gone can't be chosen`() throws {
      let folder = try TemporaryFolder()
      let gone = folder.url.appendingPathComponent("gone.md")

      #expect(OpenDialogChoice.window(for: gone, reader: FolderReader()) == nil)
    }
  }

  // MARK: Private

  /// The folder the window opens, then what's selected in it, if anything.
  private static func paths(choosing url: URL) throws -> [String] {
    let window = try #require(OpenDialogChoice.window(for: url, reader: FolderReader()))
    return [window.folder, window.state.selection].compactMap { $0?.path }
  }

  /// As the reader spells a path: the Mac's temporary folder sits behind `/private`.
  private static func listed(_ url: URL) -> String {
    url.standardizedFileURL.path
  }

  private static func alias(_ name: String, to target: URL, in folder: TemporaryFolder) throws -> URL {
    let alias = folder.url.appendingPathComponent(name)
    try URL.writeBookmarkData(target.bookmarkData(options: .suitableForBookmarkFile), to: alias)
    return alias
  }

}
