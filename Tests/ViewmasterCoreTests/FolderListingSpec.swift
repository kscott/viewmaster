import Foundation
import Testing
@testable import ViewmasterCore

enum FolderListingSpec {

  // MARK: Internal

  struct HiddenItems {

    // MARK: Internal

    @Test
    func `names starting with a dot aren't listed`() {
      #expect(listed(showingHidden: false) == ["Projects", "plan.md"])
    }

    @Test
    func `shown, hidden folders are among the folders and hidden files among the files`() {
      #expect(listed(showingHidden: true) == [".drafts", "Projects", ".gitignore", "plan.md"])
    }

    // MARK: Private

    private func listed(showingHidden: Bool) -> [String] {
      let items = FolderListing.items(from: [file("plan.md"), file(".gitignore"), folder("Projects"), folder(".drafts")])
      return FolderListing.listed(items, showingHidden: showingHidden).map(\.name)
    }

  }

  struct Order {
    @Test
    func `subfolders come before files`() {
      let names = sorted([file("a.md"), folder("zebra")])

      #expect(names == ["zebra", "a.md"])
    }

    @Test
    func `names sort regardless of case`() {
      let names = sorted([file("beta.md"), file("Alpha.md")])

      #expect(names == ["Alpha.md", "beta.md"])
    }

    @Test
    func `numbers sort in numeric order, as Finder sorts them`() {
      let names = sorted([file("note 10.md"), file("note 2.md")])

      #expect(names == ["note 2.md", "note 10.md"])
    }
  }

  struct EmptyInput {
    @Test
    func `an empty folder lists nothing`() {
      #expect(sorted([]).isEmpty)
    }
  }

  // MARK: Private

  private static func sorted(_ entries: [FolderEntry]) -> [String] {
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
