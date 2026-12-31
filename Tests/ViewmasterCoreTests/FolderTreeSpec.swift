import Foundation
import Testing
@testable import ViewmasterCore

enum FolderTreeSpec {

  // MARK: Internal

  struct Contents {
    @Test
    func `a folder not yet read has no contents`() {
      #expect(FolderTree(root: notes).contents(of: notes) == nil)
    }

    @Test
    func `replacing a folder's contents records them`() {
      let tree = FolderTree(root: notes).replacingContents(of: notes, with: .items([]))

      #expect(tree.contents(of: notes) == .items([]))
    }

    @Test
    func `a folder is found with or without a trailing slash`() {
      let tree = FolderTree(root: notes).replacingContents(of: URL(fileURLWithPath: "/notes/a/"), with: .items([]))

      #expect(tree.contents(of: URL(fileURLWithPath: "/notes/a")) == .items([]))
    }
  }

  struct Rereading {

    // MARK: Internal

    @Test
    func `a subfolder that's gone loses what was read inside it`() {
      let deep = projects.appendingPathComponent("Deep", isDirectory: true)
      let tree = withProjects
        .replacingContents(of: projects, with: .items([]))
        .replacingContents(of: deep, with: .items([]))
        .replacingContents(of: notes, with: .items([]))

      #expect(tree.contents(of: deep) == nil)
    }

    @Test
    func `a subfolder that's still there keeps what was read inside it`() {
      let tree = withProjects
        .replacingContents(of: projects, with: .items([]))
        .replacingContents(of: notes, with: withProjects.contents(of: notes) ?? .items([]))

      #expect(tree.contents(of: projects) == .items([]))
    }

    @Test
    func `a folder whose name starts the same isn't dropped with it`() {
      let tree = withProjects
        .replacingContents(of: projectsOld, with: .items([]))
        .replacingContents(of: notes, with: .items([folderItem(projectsOld)]))

      #expect(tree.contents(of: projectsOld) == .items([]))
    }

    // MARK: Private

    private let projects = URL(fileURLWithPath: "/notes/Projects", isDirectory: true)
    private let projectsOld = URL(fileURLWithPath: "/notes/Projects old", isDirectory: true)

    private var withProjects: FolderTree {
      FolderTree(root: notes).replacingContents(
        of: notes,
        with: .items([folderItem(projects), folderItem(projectsOld)]),
      )
    }

    private func folderItem(_ url: URL) -> FolderItem {
      FolderItem(entry: FolderEntry(url: url, isFolder: true, resolvedURL: url))
    }

  }

  struct Loading {
    @Test
    func `loading a folder holds everything in it, hidden items too, in the sidebar's order`() throws {
      let folder = try TemporaryFolder()
      try folder.file("b.md")
      try folder.file(".hidden")
      try folder.folder("A")

      let tree = FolderTree(root: folder.url).loading(folder.url, with: FolderReader())

      #expect(tree.contents(of: folder.url)?.items.map(\.name) == ["A", ".hidden", "b.md"])
    }

    @Test
    func `git's folder is closed, whatever is in it`() throws {
      let folder = try TemporaryFolder()
      let git = try folder.file(".git/config").deletingLastPathComponent()

      let tree = FolderTree(root: folder.url).loading(git, with: FolderReader())

      #expect(tree.contents(of: git) == .closed)
    }

    @Test
    func `a link by another name to git's folder is closed`() throws {
      let folder = try TemporaryFolder()
      let link = try folder.symlink("history", to: folder.folder(".git"))

      let tree = FolderTree(root: folder.url).loading(link, with: FolderReader())

      #expect(tree.contents(of: link) == .closed)
    }

    @Test
    func `a folder that can't be read is unreadable with the reason`() throws {
      let folder = try TemporaryFolder()
      let gone = folder.url.appendingPathComponent("gone", isDirectory: true)

      let tree = FolderTree(root: folder.url).loading(gone, with: FolderReader())

      #expect(tree.contents(of: gone) == .unreadable(reason: "It’s no longer there."))
    }

    @Test
    func `a symlink back to the opened folder is a loop naming it`() throws {
      let folder = try TemporaryFolder()
      let loop = try folder.symlink("again", to: folder.url)

      let tree = FolderTree(root: folder.url).loading(loop, with: FolderReader())

      #expect(tree.contents(of: loop) == .loop(ancestorName: folder.url.lastPathComponent))
    }

    @Test
    func `a symlink back to a folder between it and the root is a loop naming that folder`() throws {
      let folder = try TemporaryFolder()
      let projects = try folder.folder("Projects")
      try folder.folder("Projects/Deeper")
      let loop = try folder.symlink("Projects/Deeper/up", to: projects)

      let tree = FolderTree(root: folder.url).loading(loop, with: FolderReader())

      #expect(tree.contents(of: loop) == .loop(ancestorName: "Projects"))
    }

    @Test
    func `a symlink to a folder elsewhere is listed`() throws {
      let folder = try TemporaryFolder()
      let elsewhere = try TemporaryFolder()
      try elsewhere.file("away.md")
      let link = try folder.symlink("link", to: elsewhere.url)

      let tree = FolderTree(root: folder.url).loading(link, with: FolderReader())

      #expect(tree.contents(of: link)?.items.map(\.name) == ["away.md"])
    }

    @Test
    func `the opened folder never loops`() throws {
      let folder = try TemporaryFolder()

      let tree = FolderTree(root: folder.url).loading(folder.url, with: FolderReader())

      #expect(tree.contents(of: folder.url) == .items([]))
    }
  }

  struct Items {
    @Test
    func `a listed item is found by its location`() {
      #expect(listed.item(at: plan)?.name == "plan.md")
    }

    @Test
    func `an item in a folder not yet read isn't found`() {
      #expect(FolderTree(root: notes).item(at: plan) == nil)
    }

    @Test
    func `a listed link is really where it points`() {
      let link = notes.appendingPathComponent("plan-link.md")
      let target = URL(fileURLWithPath: "/elsewhere/plan.md")
      let item = FolderItem(entry: FolderEntry(url: link, isFolder: false, resolvedURL: target, isLink: true))
      let tree = FolderTree(root: notes).replacingContents(of: notes, with: .items([item]))

      #expect(tree.resolvedURL(of: link) == target)
    }

    @Test
    func `a listed item that isn't a link is really where it's listed`() {
      #expect(listed.resolvedURL(of: plan) == plan)
    }

    @Test
    func `an item in a folder not yet read is taken as where it's listed`() {
      #expect(FolderTree(root: notes).resolvedURL(of: plan) == plan)
    }
  }

  struct FoldersAbove {

    // MARK: Internal

    @Test
    func `the listed folders holding an item come outermost first`() {
      let deep = projects.appendingPathComponent("Deep", isDirectory: true)
      let tree = FolderTree(root: notes)
        .replacingContents(of: notes, with: .items([folderItem(projects)]))
        .replacingContents(of: projects, with: .items([folderItem(deep)]))

      #expect(tree.listedFolders(above: deep.appendingPathComponent("a.md")) == [projects, deep])
    }

    @Test
    func `a folder that isn't listed is left out`() {
      let tree = FolderTree(root: notes).replacingContents(of: notes, with: .items([]))

      #expect(tree.listedFolders(above: projects.appendingPathComponent("a.md")).isEmpty)
    }

    @Test
    func `an item at the top has no folders above it`() {
      #expect(listed.listedFolders(above: plan).isEmpty)
    }

    // MARK: Private

    private let projects = URL(fileURLWithPath: "/notes/Projects", isDirectory: true)

    private func folderItem(_ url: URL) -> FolderItem {
      FolderItem(entry: FolderEntry(url: url, isFolder: true, resolvedURL: url))
    }

  }

  struct OutermostGone {

    // MARK: Internal

    @Test
    func `a note in a deleted folder names the folder`() {
      #expect(withoutProjects.outermostGone(note)?.lastPathComponent == "Projects")
    }

    @Test
    func `a deleted note in a folder still there names the note`() {
      #expect(listed.outermostGone(notes.appendingPathComponent("old.md"))?.lastPathComponent == "old.md")
    }

    @Test
    func `a note still listed isn't gone`() {
      #expect(listed.outermostGone(plan) == nil)
    }

    @Test
    func `a note in a folder never read isn't known to be gone`() {
      #expect(FolderTree(root: notes).outermostGone(note) == nil)
    }

    // MARK: Private

    private let note = URL(fileURLWithPath: "/notes/Projects/Deep/README.md")

    private var withoutProjects: FolderTree {
      FolderTree(root: notes).replacingContents(of: notes, with: .items([]))
    }

  }

  struct Gone {
    @Test
    func `an item its listed folder no longer holds is gone`() {
      #expect(listed.isGone(notes.appendingPathComponent("old.md")))
    }

    @Test
    func `an item its folder still lists isn't gone`() {
      #expect(!listed.isGone(plan))
    }

    @Test
    func `an item in a folder not yet read isn't known to be gone`() {
      #expect(!FolderTree(root: notes).isGone(plan))
    }

    @Test
    func `an item in a folder that couldn't be read isn't known to be gone`() {
      let tree = FolderTree(root: notes).replacingContents(of: notes, with: .unreadable(reason: "No."))

      #expect(!tree.isGone(plan))
    }
  }

  // MARK: Private

  private static let notes = URL(fileURLWithPath: "/notes", isDirectory: true)
  private static let plan = notes.appendingPathComponent("plan.md")

  private static var listed: FolderTree {
    let item = FolderItem(entry: FolderEntry(url: plan, isFolder: false, resolvedURL: plan))
    return FolderTree(root: notes).replacingContents(of: notes, with: .items([item]))
  }

}
