import Foundation
import Testing
@testable import ViewmasterCore

enum PathPartSpec {

  // MARK: Internal

  struct Parts {
    @Test
    func `with nothing selected the path is the opened folder`() {
      #expect(PathPart.parts(root: root, item: nil) == [PathPart(name: "Notes", url: root, kind: .folder)])
    }

    @Test
    func `the path names every folder down to a note`() {
      #expect(parts(to: "work/projects/plan.md").map(\.name) == ["Notes", "work", "projects", "plan.md"])
    }

    @Test
    func `each folder in the path leads to that folder`() {
      #expect(parts(to: "work/projects/plan.md").map(\.url.path) == [
        "/Users/ken/Notes",
        "/Users/ken/Notes/work",
        "/Users/ken/Notes/work/projects",
        "/Users/ken/Notes/work/projects/plan.md",
      ])
    }

    @Test
    func `the path ends with what kind of thing is showing`() {
      #expect(parts(to: "work/plan.md").map(\.kind) == [.folder, .folder, .file(.markdown)])
    }
  }

  // MARK: Private

  private static let root = URL(fileURLWithPath: "/Users/ken/Notes", isDirectory: true)

  private static func parts(to path: String) -> [PathPart] {
    let url = root.appendingPathComponent(path)
    let item = FolderItem(entry: FolderEntry(url: url, isFolder: false, resolvedURL: url))
    return PathPart.parts(root: root, item: item)
  }

}
