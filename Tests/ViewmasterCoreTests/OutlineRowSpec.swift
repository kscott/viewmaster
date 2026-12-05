import Foundation
import Testing
@testable import ViewmasterCore

enum OutlineRowSpec {

  // MARK: Internal

  struct ItemRows {
    @Test
    func `an item row holds its item`() {
      #expect(row(.chevron).item == projects)
    }

    @Test
    func `an item row says whether its folder is expanded`() {
      #expect(OutlineRow(item: projects, depth: 0, isExpanded: true, marker: .chevron).isExpanded)
    }

    @Test
    func `an item row is identified by its item's path`() {
      #expect(row(.chevron).id == "/notes/Projects")
    }

    @Test
    func `an item row holds its marker`() {
      #expect(row(.cannotRead).marker == .cannotRead)
    }
  }

  struct Opening {
    @Test
    func `a row with a chevron opens`() {
      #expect(row(.chevron).canExpand)
    }

    @Test
    func `a row with no marker doesn't open`() {
      #expect(!row(.none).canExpand)
    }

    @Test
    func `a row that can't be read doesn't open`() {
      #expect(!row(.cannotRead).canExpand)
    }

    @Test
    func `a row that loops back doesn't open`() {
      #expect(!row(.loop(targetName: "notes")).canExpand)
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
    func `a note row has no marker`() {
      #expect(note.marker == .none)
    }

    @Test
    func `a note row's identity differs from its folder's row`() {
      #expect(note.id != row(.chevron).id)
    }
  }

  // MARK: Private

  private static let projectsURL = URL(fileURLWithPath: "/notes/Projects", isDirectory: true)

  private static let projects = FolderItem(
    entry: FolderEntry(url: projectsURL, isFolder: true, resolvedURL: projectsURL)
  )

  private static let note = OutlineRow(note: "Empty folder", in: projectsURL, depth: 1)

  private static func row(_ marker: OutlineRow.Marker) -> OutlineRow {
    OutlineRow(item: projects, depth: 0, isExpanded: false, marker: marker)
  }

}
