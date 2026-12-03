import Foundation
import Testing
@testable import ViewmasterCore

enum OutlineRowSpec {

  // MARK: Internal

  struct ItemRows {
    @Test
    func `an item row holds its item`() {
      #expect(OutlineRow(item: projects, depth: 0, isExpanded: false).item == projects)
    }

    @Test
    func `an item row says whether its folder is expanded`() {
      #expect(OutlineRow(item: projects, depth: 0, isExpanded: true).isExpanded)
    }

    @Test
    func `an item row is identified by its item's path`() {
      #expect(OutlineRow(item: projects, depth: 1, isExpanded: false).id == "/notes/Projects")
    }
  }

  struct NoteRows {
    @Test
    func `a note row holds no item`() {
      #expect(note.item == nil)
    }

    @Test
    func `a note row is never expanded`() {
      #expect(!note.isExpanded)
    }

    @Test
    func `a note row's identity differs from its folder's row`() {
      #expect(note.id != OutlineRow(item: projects, depth: 0, isExpanded: true).id)
    }
  }

  // MARK: Private

  private static let projectsURL = URL(fileURLWithPath: "/notes/Projects", isDirectory: true)

  private static let projects = FolderItem(
    entry: FolderEntry(url: projectsURL, isFolder: true, resolvedURL: projectsURL)
  )

  private static let note = OutlineRow(note: "Empty folder", in: projectsURL, depth: 1)

}
