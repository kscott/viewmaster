import Foundation
import Testing
@testable import ViewmasterCore

enum FolderItemSpec {
  struct Kinds {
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

    private func item(_ name: String, isFolder: Bool) -> FolderItem {
      let url = URL(fileURLWithPath: "/notes").appendingPathComponent(name)
      return FolderItem(entry: FolderEntry(url: url, isFolder: isFolder, resolvedURL: url))
    }
  }
}
