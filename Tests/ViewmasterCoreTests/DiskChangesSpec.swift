import Foundation
import Testing
@testable import ViewmasterCore

/// The window knows its folder as `/notes`; the watcher spells it `/private/notes`. Read so far:
/// `/notes` (holding `Projects/` and `plan.md`) and `/notes/Projects` (holding `a.md`).
enum DiskChangesSpec {

  // MARK: Internal

  struct Rereading {
    @Test
    func `a changed file's folder is read again`() {
      #expect(rereads(["/private/notes/Projects/a.md"]) == ["/notes/Projects"])
    }

    @Test
    func `a changed folder that's been read is read again along with its own folder`() {
      #expect(rereads(["/private/notes/Projects"]) == ["/notes/Projects", "/notes"])
    }

    @Test
    func `a change in a folder not yet read reads nothing`() {
      #expect(changes(["/private/notes/Archive/old.md"]).foldersToReread.isEmpty)
    }

    @Test
    func `the opened folder changing reads it again`() {
      #expect(rereads(["/private/notes"]) == ["/notes"])
    }

    @Test
    func `several changes in one folder read it once`() {
      let paths = ["/private/notes/Projects/a.md", "/private/notes/Projects/b.md"]

      #expect(rereads(paths) == ["/notes/Projects"])
    }

    @Test
    func `a change in a real folder, spelled as the file system reports it, is read again`() throws {
      let folder = try TemporaryFolder()
      let reader = FolderReader()
      let watched = reader.canonicalURL(of: folder.url)
      let tree = FolderTree(root: folder.url).loading(folder.url, with: reader)

      let changes = DiskChanges(
        paths: [watched.appendingPathComponent("new.md").path],
        watchedRoot: watched,
        tree: tree,
        selection: nil,
      )

      #expect(changes.foldersToReread.map(\.path) == [folder.url.path])
    }

    @Test
    func `changes outside the watched folder are ignored`() {
      #expect(changes(["/private/notesbook/a.md", "/elsewhere/b.md"]).foldersToReread.isEmpty)
    }
  }

  struct Pane {
    @Test
    func `the shown file changing affects the pane`() {
      #expect(changes(["/private/notes/plan.md"], selection: plan).isPaneAffected)
    }

    @Test
    func `another file changing doesn't affect the pane`() {
      #expect(!changes(["/private/notes/Projects/a.md"], selection: plan).isPaneAffected)
    }

    @Test
    func `a change directly inside the shown folder affects the pane`() {
      #expect(changes(["/private/notes/Projects/README.md"], selection: projects).isPaneAffected)
    }

    @Test
    func `with nothing selected a change in the opened folder affects the pane`() {
      #expect(changes(["/private/notes/README.md"]).isPaneAffected)
    }

    @Test
    func `a folder above the shown file changing affects the pane`() {
      #expect(changes(["/private/notes/Projects"], selection: projects.appendingPathComponent("a.md")).isPaneAffected)
    }

    @Test
    func `a change deeper inside the shown folder doesn't affect the pane`() {
      #expect(!changes(["/private/notes/Projects/Deep/x.md"], selection: notes).isPaneAffected)
    }
  }

  // MARK: Private

  private static let notes = URL(fileURLWithPath: "/notes", isDirectory: true)
  private static let projects = notes.appendingPathComponent("Projects", isDirectory: true)
  private static let plan = notes.appendingPathComponent("plan.md")

  private static var tree: FolderTree {
    let a = projects.appendingPathComponent("a.md")
    return FolderTree(root: notes)
      .replacingContents(of: notes, with: .items([item(projects, isFolder: true), item(plan, isFolder: false)]))
      .replacingContents(of: projects, with: .items([item(a, isFolder: false)]))
  }

  /// Compared as paths: `/notes/Projects` and `/notes/Projects/` are the same folder.
  private static func rereads(_ paths: [String]) -> [String] {
    changes(paths).foldersToReread.map(\.path)
  }

  private static func changes(_ paths: [String], selection: URL? = nil) -> DiskChanges {
    DiskChanges(
      paths: paths,
      watchedRoot: URL(fileURLWithPath: "/private/notes", isDirectory: true),
      tree: tree,
      selection: selection,
    )
  }

  private static func item(_ url: URL, isFolder: Bool) -> FolderItem {
    FolderItem(entry: FolderEntry(url: url, isFolder: isFolder, resolvedURL: url))
  }

}
