import Foundation
import Testing
@testable import ViewmasterCore

/// The fixture: `/notes` holds `Projects/` (with `Deeper/` and `a.md`), `Empty/` and `plan.md`;
/// `Deeper/` holds `note.md`.
enum OutlineSpec {

  // MARK: Internal

  struct Rows {
    @Test
    func `a tree with nothing read shows no rows`() {
      #expect(Outline.rows(tree: FolderTree(root: notes), expanded: []).isEmpty)
    }

    @Test
    func `the opened folder's items are the top level`() {
      #expect(names(expanded: []) == ["Projects", "Empty", "plan.md"])
    }

    @Test
    func `an expanded folder's items follow it`() {
      #expect(names(expanded: [projects]) == ["Projects", "Deeper", "a.md", "Empty", "plan.md"])
    }

    @Test
    func `items are one level deeper than their folder`() {
      let depths = Outline.rows(tree: tree, expanded: [projects, deeper]).map(\.depth)

      #expect(depths == [0, 1, 2, 1, 0, 0])
    }

    @Test
    func `a folder inside a collapsed folder stays hidden even when expanded`() {
      #expect(names(expanded: [deeper]) == ["Projects", "Empty", "plan.md"])
    }

    @Test
    func `an expanded folder is marked expanded`() {
      let rows = Outline.rows(tree: tree, expanded: [projects])

      #expect(rows.first?.isExpanded == true)
    }

    @Test
    func `an expanded empty folder shows a note under it`() {
      let rows = Outline.rows(tree: tree, expanded: [empty])

      #expect(rows[2] == OutlineRow(note: "Empty folder", in: empty, depth: 1))
    }

    @Test
    func `an expanded folder not yet read shows nothing under it`() {
      let unread = FolderTree(root: notes).replacingContents(of: notes, with: .items([folder(projects)]))

      #expect(Outline.rows(tree: unread, expanded: [projects]).count == 1)
    }
  }

  struct Clicks {
    @Test
    func `clicking a file selects it`() {
      #expect(Outline.clicked(file(plan), state: WindowState()).selection == plan)
    }

    @Test
    func `clicking a collapsed folder selects it`() {
      #expect(Outline.clicked(folder(projects), state: WindowState()).selection == projects)
    }

    @Test
    func `clicking a collapsed folder expands it`() {
      #expect(Outline.clicked(folder(projects), state: WindowState()).expanded == [projects])
    }

    @Test
    func `clicking an expanded folder that isn't selected keeps it expanded`() {
      let state = WindowState(selection: plan, expanded: [projects])

      #expect(Outline.clicked(folder(projects), state: state).expanded == [projects])
    }

    @Test
    func `clicking the selected expanded folder collapses it`() {
      let state = WindowState(selection: projects, expanded: [projects])

      #expect(Outline.clicked(folder(projects), state: state).expanded.isEmpty)
    }

    @Test
    func `clicking the selected expanded folder keeps it selected`() {
      let state = WindowState(selection: projects, expanded: [projects])

      #expect(Outline.clicked(folder(projects), state: state).selection == projects)
    }
  }

  struct UpAndDown {
    @Test
    func `down with nothing selected selects the first item`() {
      #expect(pressing(.down, from: nil) == projects)
    }

    @Test
    func `up with nothing selected selects the last item`() {
      #expect(pressing(.up, from: nil) == plan)
    }

    @Test
    func `down selects the next item`() {
      #expect(pressing(.down, from: projects) == empty)
    }

    @Test
    func `up selects the item before`() {
      #expect(pressing(.up, from: plan) == empty)
    }

    @Test
    func `down on the last item stays there`() {
      #expect(pressing(.down, from: plan) == plan)
    }

    @Test
    func `up on the first item stays there`() {
      #expect(pressing(.up, from: projects) == projects)
    }

    @Test
    func `down passes over a note to the next item`() {
      #expect(pressing(.down, from: empty, expanded: [empty]) == plan)
    }

    @Test
    func `down goes into an expanded folder`() {
      #expect(pressing(.down, from: projects, expanded: [projects]) == deeper)
    }

    @Test
    func `arrows in a sidebar with no rows change nothing`() {
      let state = WindowState(selection: plan)

      #expect(Outline.key(.down, state: state, rows: []) == state)
    }
  }

  struct Right {
    @Test
    func `right expands a collapsed folder`() {
      #expect(expandedAfter(.right, from: projects) == [projects])
    }

    @Test
    func `right on an expanded folder leaves it expanded`() {
      #expect(expandedAfter(.right, from: projects, expanded: [projects]) == [projects])
    }

    @Test
    func `right on a file changes nothing`() {
      #expect(expandedAfter(.right, from: plan).isEmpty)
    }

    @Test
    func `right with nothing selected changes nothing`() {
      #expect(expandedAfter(.right, from: nil).isEmpty)
    }
  }

  struct Left {
    @Test
    func `left collapses an expanded folder`() {
      #expect(expandedAfter(.left, from: projects, expanded: [projects]).isEmpty)
    }

    @Test
    func `left on a collapsed folder selects the folder holding it`() {
      #expect(pressing(.left, from: deeper, expanded: [projects]) == projects)
    }

    @Test
    func `left on a file selects the folder holding it`() {
      #expect(pressing(.left, from: deeperNote, expanded: [projects, deeper]) == deeper)
    }

    @Test
    func `left on a top-level item stays there`() {
      #expect(pressing(.left, from: plan) == plan)
    }

    @Test
    func `left with nothing selected changes nothing`() {
      #expect(pressing(.left, from: nil) == nil)
    }
  }

  struct Loading {
    @Test
    func `a tree with nothing read loads the opened folder`() {
      #expect(Outline.foldersToLoad(state: WindowState(), tree: FolderTree(root: notes)) == [notes])
    }

    @Test
    func `an expanded folder not yet read is loaded`() {
      let unread = FolderTree(root: notes).replacingContents(of: notes, with: .items([folder(projects)]))

      #expect(Outline.foldersToLoad(state: WindowState(expanded: [projects]), tree: unread) == [projects])
    }

    @Test
    func `folders already read aren't loaded again`() {
      #expect(Outline.foldersToLoad(state: WindowState(expanded: [projects, deeper]), tree: tree).isEmpty)
    }

    @Test
    func `a folder inside a collapsed folder isn't loaded`() {
      let unread = tree.replacingContents(of: projects, with: .items([folder(deeper)]))
      let state = WindowState(expanded: [deeper])

      #expect(Outline.foldersToLoad(state: state, tree: unread).isEmpty)
    }
  }

  // MARK: Private

  private static let notes = URL(fileURLWithPath: "/notes", isDirectory: true)
  private static let projects = notes.appendingPathComponent("Projects", isDirectory: true)
  private static let deeper = projects.appendingPathComponent("Deeper", isDirectory: true)
  private static let deeperNote = deeper.appendingPathComponent("note.md")
  private static let empty = notes.appendingPathComponent("Empty", isDirectory: true)
  private static let plan = notes.appendingPathComponent("plan.md")

  private static var tree: FolderTree {
    FolderTree(root: notes)
      .replacingContents(of: notes, with: .items([folder(projects), folder(empty), file(plan)]))
      .replacingContents(of: projects, with: .items([folder(deeper), file(projects.appendingPathComponent("a.md"))]))
      .replacingContents(of: deeper, with: .items([file(deeperNote)]))
      .replacingContents(of: empty, with: .items([]))
  }

  private static func names(expanded: Set<URL>) -> [String] {
    Outline.rows(tree: tree, expanded: expanded).compactMap(\.item?.name)
  }

  private static func pressing(_ key: OutlineKey, from selection: URL?, expanded: Set<URL> = []) -> URL? {
    after(key, from: selection, expanded: expanded).selection
  }

  private static func expandedAfter(_ key: OutlineKey, from selection: URL?, expanded: Set<URL> = []) -> Set<URL> {
    after(key, from: selection, expanded: expanded).expanded
  }

  private static func after(_ key: OutlineKey, from selection: URL?, expanded: Set<URL>) -> WindowState {
    let state = WindowState(selection: selection, expanded: expanded)
    return Outline.key(key, state: state, rows: Outline.rows(tree: tree, expanded: expanded))
  }

  private static func folder(_ url: URL) -> FolderItem {
    FolderItem(entry: FolderEntry(url: url, isFolder: true, resolvedURL: url))
  }

  private static func file(_ url: URL) -> FolderItem {
    FolderItem(entry: FolderEntry(url: url, isFolder: false, resolvedURL: url))
  }

}
