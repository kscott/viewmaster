import Foundation
import Testing
@testable import ViewmasterCore

enum FolderContentsSpec {

  // MARK: Internal

  struct Items {
    @Test
    func `a listed folder gives its items`() {
      #expect(FolderContents.items([plan]).items == [plan])
    }

    @Test
    func `a folder that couldn't be read gives no items`() {
      #expect(FolderContents.unreadable(reason: "Permission denied.").items.isEmpty)
    }

    @Test
    func `a folder that loops back gives no items`() {
      #expect(FolderContents.loop(ancestorName: "Notes").items.isEmpty)
    }
  }

  struct Notes {
    @Test
    func `a folder with items needs no note`() {
      #expect(FolderContents.items([plan]).note == nil)
    }

    @Test
    func `an empty folder says it's empty`() {
      #expect(FolderContents.items([]).note == "Empty folder")
    }

    @Test
    func `a folder that couldn't be read says why`() {
      #expect(FolderContents.unreadable(reason: "Permission denied.").note == "Can’t read. Permission denied.")
    }

    @Test
    func `a folder that loops back names the folder it leads to`() {
      #expect(FolderContents.loop(ancestorName: "Notes").note == "Loops back to “Notes”.")
    }
  }

  // MARK: Private

  private static let plan: FolderItem = {
    let url = URL(fileURLWithPath: "/notes/plan.md")
    return FolderItem(entry: FolderEntry(url: url, isFolder: false, resolvedURL: url))
  }()

}
