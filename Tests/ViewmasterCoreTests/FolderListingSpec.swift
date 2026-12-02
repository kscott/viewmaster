import Foundation
import Testing
@testable import ViewmasterCore

enum FolderListingSpec {

  // MARK: Internal

  struct HiddenItems {
    @Test
    func `names starting with a dot aren't listed`() {
      let names = listed([file(".DS_Store"), folder(".git"), file("plan.md")])

      #expect(names == ["plan.md"])
    }
  }

  struct Order {
    @Test
    func `subfolders come before files`() {
      let names = listed([file("a.md"), folder("zebra")])

      #expect(names == ["zebra", "a.md"])
    }

    @Test
    func `names sort regardless of case`() {
      let names = listed([file("beta.md"), file("Alpha.md")])

      #expect(names == ["Alpha.md", "beta.md"])
    }

    @Test
    func `numbers sort in numeric order, as Finder sorts them`() {
      let names = listed([file("note 10.md"), file("note 2.md")])

      #expect(names == ["note 2.md", "note 10.md"])
    }
  }

  struct EmptyInput {
    @Test
    func `an empty folder lists nothing`() {
      #expect(listed([]).isEmpty)
    }
  }

  // MARK: Private

  private static func listed(_ entries: [FolderEntry]) -> [String] {
    FolderListing.items(from: entries).map(\.name)
  }

  private static func file(_ name: String) -> FolderEntry {
    entry(name, isFolder: false)
  }

  private static func folder(_ name: String) -> FolderEntry {
    entry(name, isFolder: true)
  }

  private static func entry(_ name: String, isFolder: Bool) -> FolderEntry {
    let url = URL(fileURLWithPath: "/notes").appendingPathComponent(name)
    return FolderEntry(url: url, isFolder: isFolder, resolvedURL: url)
  }

}
