import Foundation
import Testing
@testable import ViewmasterCore

enum FolderContentsSpec {
  struct Items {
    @Test
    func `a folder that's been read gives its items`() {
      let url = URL(fileURLWithPath: "/notes/plan.md")
      let plan = FolderItem(entry: FolderEntry(url: url, isFolder: false, resolvedURL: url))

      #expect(FolderContents.items([plan]).items == [plan])
    }

    @Test(arguments: [
      FolderContents.unreadable(reason: "Permission denied."),
      .loop(ancestorName: "Notes"),
      .closed,
    ])
    func `a folder that can't be listed gives no items`(contents: FolderContents) {
      #expect(contents.items.isEmpty)
    }
  }
}
