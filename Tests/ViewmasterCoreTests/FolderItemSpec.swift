import Foundation
import Testing
@testable import ViewmasterCore

enum FolderItemSpec {
  struct Kinds {

    // MARK: Internal

    @Test
    func `a folder entry becomes a folder item`() {
      #expect(item("projects", isFolder: true).kind == .folder)
    }

    @Test
    func `a file entry takes its kind from its extension`() {
      #expect(item("plan.md", isFolder: false).kind == .file(.markdown))
    }

    @Test
    func `a folder named like a Markdown file is still a folder`() {
      #expect(item("archive.md", isFolder: true).isFolder)
    }

    @Test
    func `a link entry becomes a link item`() {
      let url = URL(fileURLWithPath: "/notes/shortcut")
      let entry = FolderEntry(url: url, isFolder: true, resolvedURL: url, isLink: true)
      #expect(FolderItem(entry: entry).isLink)
    }

    @Test
    func `a symlink to a file is the kind its target is, whatever it's called`() {
      let link = URL(fileURLWithPath: "/notes/latest")
      let target = URL(fileURLWithPath: "/notes/plan.md")
      let entry = FolderEntry(url: link, isFolder: false, resolvedURL: target, isLink: true)

      #expect(FolderItem(entry: entry).kind == .file(.markdown))
    }

    // MARK: Private

    private func item(_ name: String, isFolder: Bool) -> FolderItem {
      let url = URL(fileURLWithPath: "/notes").appendingPathComponent(name)
      return FolderItem(entry: FolderEntry(url: url, isFolder: isFolder, resolvedURL: url))
    }

  }

  struct Hidden {

    // MARK: Internal

    @Test
    func `a name that starts with a dot is hidden`() {
      #expect(item("/notes/.drafts").isHidden)
    }

    @Test
    func `an item inside a hidden folder isn't hidden itself`() {
      #expect(!item("/notes/.drafts/plan.md").isHidden)
    }

    @Test
    func `git's folder is git's own`() {
      #expect(item("/notes/.git").isGitFile)
    }

    @Test
    func `a link by another name that leads to git's folder is git's own`() {
      #expect(item("/notes/history", leadingTo: "/notes/.git").isGitFile)
    }

    @Test
    func `any other hidden item isn't git's own`() {
      #expect(!item("/notes/.gitignore").isGitFile)
    }

    // MARK: Private

    private func item(_ path: String, leadingTo target: String? = nil) -> FolderItem {
      let resolved = URL(fileURLWithPath: target ?? path)
      return FolderItem(entry: FolderEntry(url: URL(fileURLWithPath: path), isFolder: true, resolvedURL: resolved))
    }

  }
}
