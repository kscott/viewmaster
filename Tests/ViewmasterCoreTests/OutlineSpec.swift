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
    func `an empty opened folder shows a note`() {
      let bare = FolderTree(root: notes).replacingContents(of: notes, with: .items([]))

      #expect(Outline.rows(tree: bare, expanded: []) == [OutlineRow(note: "Empty folder", in: notes, depth: 0)])
    }

    @Test
    func `an opened folder that's gone or can't be read leaves the sidebar empty`() {
      let gone = FolderTree(root: notes).replacingContents(of: notes, with: .unreadable(reason: "It’s no longer there."))

      #expect(Outline.rows(tree: gone, expanded: []).isEmpty)
    }
  }

  struct Markers {

    // MARK: Internal

    @Test
    func `a folder with items has a chevron`() {
      #expect(row(projects, expanded: []).marker == .chevron)
    }

    @Test
    func `an empty folder has no marker`() {
      #expect(row(empty, expanded: []).marker == .none)
    }

    @Test
    func `a file has no marker`() {
      #expect(row(plan, expanded: []).marker == .none)
    }

    @Test
    func `a folder that can't be read is marked so`() {
      #expect(marker(of: empty, as: .unreadable(reason: "Permission denied.")) == .cannotRead)
    }

    @Test
    func `a folder that loops back is marked with the folder it leads to`() {
      #expect(marker(of: empty, as: .loop(ancestorName: "notes")) == .loop(targetName: "notes"))
    }

    @Test
    func `an empty folder stays closed even when expanded`() {
      #expect(!row(empty, expanded: [empty]).isExpanded)
    }

    @Test
    func `a folder that can't be read stays closed even when expanded`() {
      let locked = tree.replacingContents(of: empty, with: .unreadable(reason: "Permission denied."))

      #expect(Outline.rows(tree: locked, expanded: [empty]).count == 3)
    }

    // MARK: Private

    private func marker(of folder: URL, as contents: FolderContents) -> OutlineRow.Marker? {
      let changed = tree.replacingContents(of: folder, with: contents)
      return Outline.rows(tree: changed, expanded: []).first { $0.item?.url == folder }?.marker
    }

  }

  struct Readiness {
    @Test
    func `a folder's items wait until each of its subfolders has been read`() {
      let unread = FolderTree(root: notes).replacingContents(of: notes, with: .items([folder(projects)]))

      #expect(Outline.rows(tree: unread, expanded: []).isEmpty)
    }

    @Test
    func `an expanded folder's items wait until each of its subfolders has been read`() {
      let unread = FolderTree(root: notes)
        .replacingContents(of: notes, with: .items([folder(projects)]))
        .replacingContents(of: projects, with: .items([folder(deeper)]))

      #expect(Outline.rows(tree: unread, expanded: [projects]).count == 1)
    }
  }

  struct Clicks {
    @Test
    func `clicking a file selects it`() {
      #expect(clicking(plan, in: WindowState()).selection == plan)
    }

    @Test
    func `clicking a collapsed folder selects it`() {
      #expect(clicking(projects, in: WindowState()).selection == projects)
    }

    @Test
    func `clicking a collapsed folder expands it`() {
      #expect(clicking(projects, in: WindowState()).expanded == [projects])
    }

    @Test
    func `clicking an empty folder selects it`() {
      #expect(clicking(empty, in: WindowState()).selection == empty)
    }

    @Test
    func `clicking an empty folder doesn't expand it`() {
      #expect(clicking(empty, in: WindowState()).expanded.isEmpty)
    }

    @Test
    func `clicking an expanded folder that isn't selected keeps it expanded`() {
      let state = WindowState(selection: plan, expanded: [projects])

      #expect(clicking(projects, in: state).expanded == [projects])
    }

    @Test
    func `clicking the selected expanded folder collapses it`() {
      let state = WindowState(selection: projects, expanded: [projects])

      #expect(clicking(projects, in: state).expanded.isEmpty)
    }

    @Test
    func `clicking the selected expanded folder keeps it selected`() {
      let state = WindowState(selection: projects, expanded: [projects])

      #expect(clicking(projects, in: state).selection == projects)
    }

    @Test
    func `clicking a note changes nothing`() {
      let state = WindowState(selection: plan)

      #expect(Outline.clicked(OutlineRow(note: "Empty folder", in: notes, depth: 0), state: state) == state)
    }
  }

  /// ⌘-click, as in Finder: on the selected item it deselects; elsewhere it's a plain click.
  struct CommandClicks {
    @Test
    func `command-clicking the selected item leaves nothing selected`() {
      #expect(commandClicking(plan, in: WindowState(selection: plan)).selection == nil)
    }

    @Test
    func `command-clicking the selected folder leaves its expansion alone`() {
      let state = WindowState(selection: projects, expanded: [projects])

      #expect(commandClicking(projects, in: state).expanded == [projects])
    }

    @Test
    func `command-clicking an item that isn't selected selects it`() {
      #expect(commandClicking(plan, in: WindowState(selection: projects)).selection == plan)
    }

    @Test
    func `command-clicking a collapsed folder that isn't selected expands it`() {
      #expect(commandClicking(projects, in: WindowState()).expanded == [projects])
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
    func `arrows in an empty opened folder change nothing`() {
      let bare = FolderTree(root: notes).replacingContents(of: notes, with: .items([]))
      let state = WindowState()

      #expect(Outline.key(.down, state: state, rows: Outline.rows(tree: bare, expanded: [])) == state)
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
    func `right on an empty folder changes nothing`() {
      #expect(expandedAfter(.right, from: empty).isEmpty)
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
    func `the opened folder's subfolders are read before its items show`() {
      let unread = FolderTree(root: notes).replacingContents(of: notes, with: .items([folder(projects)]))

      #expect(Outline.foldersToLoad(state: WindowState(), tree: unread) == [projects])
    }

    @Test
    func `a folder on view has its subfolders read ahead, ready to open`() {
      let unread = FolderTree(root: notes)
        .replacingContents(of: notes, with: .items([folder(projects)]))
        .replacingContents(of: projects, with: .items([folder(deeper)]))

      #expect(Outline.foldersToLoad(state: WindowState(), tree: unread) == [deeper])
    }

    @Test
    func `folders already read aren't loaded again`() {
      #expect(Outline.foldersToLoad(state: WindowState(expanded: [projects, deeper]), tree: tree).isEmpty)
    }

    @Test
    func `nothing more than two levels below what's on view is read`() {
      let deepest = deeper.appendingPathComponent("Deepest", isDirectory: true)
      let readAhead = FolderTree(root: notes)
        .replacingContents(of: notes, with: .items([folder(projects)]))
        .replacingContents(of: projects, with: .items([folder(deeper)]))
        .replacingContents(of: deeper, with: .items([folder(deepest)]))

      #expect(Outline.foldersToLoad(state: WindowState(), tree: readAhead).isEmpty)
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

  private static func row(_ url: URL, expanded: Set<URL>) -> OutlineRow {
    Outline.rows(tree: tree, expanded: expanded).first { $0.item?.url == url } ?? OutlineRow(note: "", in: url, depth: 0)
  }

  private static func clicking(_ url: URL, in state: WindowState) -> WindowState {
    Outline.clicked(row(url, expanded: state.expanded), state: state)
  }

  private static func commandClicking(_ url: URL, in state: WindowState) -> WindowState {
    Outline.clicked(row(url, expanded: state.expanded), state: state, holdingCommand: true)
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
