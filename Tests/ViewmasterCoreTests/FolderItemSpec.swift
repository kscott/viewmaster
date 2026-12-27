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
}
