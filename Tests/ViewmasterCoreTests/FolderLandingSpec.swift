import Foundation
import Testing
@testable import ViewmasterCore

enum FolderLandingSpec {

  // MARK: Internal

  struct LandingPages {
    @Test
    func `a folder with a README shows it`() {
      #expect(landing([file("README.md"), file("plan.md")]) == .file(url("README.md"), kind: .markdown))
    }

    @Test
    func `a README is chosen before an index`() {
      #expect(landing([file("index.md"), file("README.md")]) == .file(url("README.md"), kind: .markdown))
    }

    @Test
    func `a folder with only an index shows it`() {
      #expect(landing([file("index.md")]) == .file(url("index.md"), kind: .markdown))
    }

    @Test
    func `the README's name matches in any case`() {
      #expect(landing([file("readme.MD")]) == .file(url("readme.MD"), kind: .markdown))
    }

    @Test
    func `a README with another Markdown extension counts`() {
      #expect(landing([file("README.markdown")]) == .file(url("README.markdown"), kind: .markdown))
    }

    @Test
    func `a README that isn't Markdown doesn't count`() {
      #expect(landing([file("README.txt")]) == .placeholder(name: "Notes", folderCount: 0, fileCount: 1))
    }

    @Test
    func `a folder named README isn't a landing page`() {
      #expect(landing([folder("readme")]) == .placeholder(name: "Notes", folderCount: 1, fileCount: 0))
    }
  }

  struct WebPages {
    @Test(arguments: ["index.html", "Index.HTM"])
    func `a folder with no note of its own shows its index page`(name: String) {
      #expect(landing([file("about.html"), file(name)]) == .file(url(name), kind: .webPage))
    }

    @Test(arguments: ["README.md", "index.md"])
    func `a note comes before an index page`(name: String) {
      #expect(landing([file("index.html"), file(name)]) == .file(url(name), kind: .markdown))
    }

    @Test
    func `any other HTML page doesn't count`() {
      #expect(landing([file("README.html")]) == .placeholder(name: "Notes", folderCount: 0, fileCount: 1))
    }
  }

  struct Placeholder {
    @Test
    func `a folder with neither counts its subfolders and files`() {
      let items = [folder("Projects"), folder("Archive"), file("plan.md")]

      #expect(landing(items) == .placeholder(name: "Notes", folderCount: 2, fileCount: 1))
    }

    @Test
    func `an empty folder counts nothing`() {
      #expect(landing([]) == .placeholder(name: "Notes", folderCount: 0, fileCount: 0))
    }
  }

  // MARK: Private

  private static func landing(_ items: [FolderItem]) -> FolderLanding {
    FolderLanding(items: items, folderName: "Notes")
  }

  private static func url(_ name: String) -> URL {
    URL(fileURLWithPath: "/Notes").appendingPathComponent(name)
  }

  private static func file(_ name: String) -> FolderItem {
    FolderItem(entry: FolderEntry(url: url(name), isFolder: false, resolvedURL: url(name)))
  }

  private static func folder(_ name: String) -> FolderItem {
    FolderItem(entry: FolderEntry(url: url(name), isFolder: true, resolvedURL: url(name)))
  }

}
