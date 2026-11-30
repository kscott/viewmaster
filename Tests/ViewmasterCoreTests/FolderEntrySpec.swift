import Foundation
import Testing
@testable import ViewmasterCore

enum FolderEntrySpec {
  struct Names {
    @Test
    func `the name is the last part of the item's location`() {
      let url = URL(fileURLWithPath: "/notes/projects/viewmaster.md")
      let entry = FolderEntry(url: url, isFolder: false, resolvedURL: url)

      #expect(entry.name == "viewmaster.md")
    }
  }
}
