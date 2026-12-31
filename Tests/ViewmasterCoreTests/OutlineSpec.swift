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
    func `the opened folder's own row comes first`() {
      #expect(Outline.rows(tree: tree, expanded: []).first == folderRow)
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
    func `items are one level deeper than their folder, and the top level sits under the folder row`() {
      let depths = Outline.rows(tree: tree, expanded: [projects, deeper]).map(\.depth)

      #expect(depths == [0, 1, 2, 3, 2, 1, 1])
    }

    @Test
    func `a folder inside a collapsed folder stays hidden even when expanded`() {
      #expect(names(expanded: [deeper]) == ["Projects", "Empty", "plan.md"])
    }

    @Test
    func `an expanded folder is marked expanded`() {
      #expect(row(projects, expanded: [projects]).isExpanded)
    }

    @Test
    func `an empty opened folder shows its own row and a note`() {
      let bare = FolderTree(root: notes).replacingContents(of: notes, with: .items([]))

      #expect(Outline.rows(tree: bare, expanded: []) == [folderRow, OutlineRow(note: "Empty folder", in: notes, depth: 1)])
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

      #expect(Outline.rows(tree: locked, expanded: [empty]).count == 4)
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

      #expect(Outline.rows(tree: unread, expanded: [projects]).count == 2)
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

    @Test
    func `clicking the folder row leaves nothing selected, so the folder's page shows`() {
      #expect(Outline.clicked(folderRow, state: WindowState(selection: plan)).selection == nil)
    }

    @Test
    func `clicking the folder row leaves the open folders open`() {
      let state = WindowState(selection: plan, expanded: [projects])

      #expect(Outline.clicked(folderRow, state: state).expanded == [projects])
    }
  }

  /// A click on a folder's disclosure opens or closes it in the sidebar; the page stays (FR-004).
  struct Disclosure {
    @Test
    func `the disclosure opens a closed folder`() {
      #expect(toggling(projects, in: WindowState()).expanded == [projects])
    }

    @Test
    func `the disclosure closes an open folder`() {
      #expect(toggling(projects, in: WindowState(expanded: [projects])).expanded.isEmpty)
    }

    @Test
    func `the disclosure leaves the selection where it was`() {
      #expect(toggling(projects, in: WindowState(selection: plan)).selection == plan)
    }

    @Test
    func `toggling a file changes nothing`() {
      let state = WindowState(selection: projects)

      #expect(toggling(plan, in: state) == state)
    }

    @Test
    func `toggling an empty folder changes nothing`() {
      let state = WindowState()

      #expect(toggling(empty, in: state) == state)
    }

    @Test
    func `toggling a folder that can't be read changes nothing`() throws {
      let locked = tree.replacingContents(of: empty, with: .unreadable(reason: "Permission denied."))
      let row = try #require(Outline.rows(tree: locked, expanded: []).first { $0.item?.url == empty })
      let state = WindowState()

      #expect(Outline.toggled(row, state: state) == state)
    }

    @Test
    func `toggling the folder row changes nothing`() {
      let state = WindowState(selection: plan)

      #expect(Outline.toggled(folderRow, state: state) == state)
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

    @Test
    func `command-clicking the folder row changes nothing, since it can't be deselected`() {
      let state = WindowState(selection: plan)

      #expect(Outline.clicked(folderRow, state: state, holdingCommand: true) == state)
    }
  }

  struct UpAndDown {
    @Test
    func `down from the folder row selects the first item`() {
      #expect(pressing(.down, from: nil) == projects)
    }

    @Test
    func `up on the folder row stays there`() {
      #expect(pressing(.up, from: nil) == nil)
    }

    @Test
    func `up from the first item selects the folder row`() {
      #expect(pressing(.up, from: projects) == nil)
    }

    @Test
    func `up from a selection that isn't on view selects the last item`() {
      #expect(pressing(.up, from: deeperNote) == plan)
    }

    @Test
    func `down from a selection that isn't on view selects the first row, the folder row`() {
      #expect(pressing(.down, from: deeperNote) == nil)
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

    @Test
    func `right with a selection that isn't on view changes nothing`() {
      let state = WindowState(selection: deeperNote)

      #expect(Outline.key(.right, state: state, rows: Outline.rows(tree: tree, expanded: [])) == state)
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
    func `left on a top-level item selects the folder row`() {
      #expect(pressing(.left, from: plan, expanded: [projects]) == nil)
    }

    @Test
    func `left on the folder row stays there`() {
      #expect(pressing(.left, from: nil) == nil)
    }

    @Test
    func `left with a selection that isn't on view changes nothing`() {
      #expect(pressing(.left, from: deeperNote) == deeperNote)
    }
  }

  /// What the outline view asks for, level by level.
  struct Children {
    @Test
    func `the top level is the folder row alone`() {
      #expect(children(of: nil, expanded: [projects]) == ["notes"])
    }

    @Test
    func `an open folder's children are its own items, not deeper ones`() {
      #expect(children(of: projects, expanded: [projects, deeper]) == ["Deeper", "a.md"])
    }

    @Test
    func `a closed folder has no children`() {
      #expect(children(of: projects, expanded: []).isEmpty)
    }

    @Test
    func `a file has no children`() {
      #expect(children(of: plan, expanded: [projects]).isEmpty)
    }

    @Test
    func `the folder row's children are the opened folder's items`() {
      let rows = Outline.rows(tree: tree, expanded: [projects])

      #expect(Outline.children(of: folderRow, in: rows).map(\.id) == [projects.path, empty.path, plan.path])
    }

    @Test
    func `a row not in the outline has no children`() {
      let rows = Outline.rows(tree: tree, expanded: [])

      #expect(Outline.children(of: row(projects, expanded: [projects]), in: rows).isEmpty)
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

  /// `/notes` holds `.drafts/` (with `idea.md`), `.git/`, `Dots/` (with only `.keep`), `.env` and `plan.md`.
  struct HiddenItems {

    // MARK: Internal

    @Test
    func `hidden items are left out`() {
      #expect(names(showingHidden: false) == ["Dots", "plan.md"])
    }

    @Test
    func `hidden items show when the window shows them`() {
      #expect(names(showingHidden: true) == [".drafts", ".git", "Dots", ".env", "plan.md"])
    }

    @Test
    func `a folder open inside the hidden ones is open again when they show`() {
      #expect(names(expanded: [drafts], showingHidden: true).prefix(2) == [".drafts", "idea.md"])
    }

    @Test
    func `a folder holding only hidden items has no chevron while they're hidden`() {
      #expect(marker(of: dots, showingHidden: false) == OutlineRow.Marker.none)
    }

    @Test
    func `a folder holding only hidden items has a chevron when they show`() {
      #expect(marker(of: dots, showingHidden: true) == .chevron)
    }

    @Test
    func `an opened folder holding only hidden items says it's empty while they're hidden`() {
      let tree = FolderTree(root: notes).replacingContents(of: notes, with: .items([file(env)]))

      #expect(Outline.rows(tree: tree, expanded: []).last == OutlineRow(note: "Empty folder", in: notes, depth: 1))
    }

    @Test
    func `a hidden folder not yet read holds nothing up while it's hidden`() {
      #expect(names(in: draftsUnread, showingHidden: false) == ["Dots", "plan.md"])
    }

    @Test
    func `a hidden folder not yet read isn't read while it's hidden`() {
      #expect(Outline.foldersToLoad(state: WindowState(), tree: draftsUnread).isEmpty)
    }

    @Test
    func `the other rows stay until the hidden folders have been read`() {
      #expect(names(in: draftsUnread, showingHidden: true) == ["Dots", "plan.md"])
    }

    @Test
    func `hidden folders are read once they're to show`() {
      #expect(Outline.foldersToLoad(state: WindowState(showsHiddenItems: true), tree: draftsUnread) == [drafts])
    }

    @Test
    func `an open folder never says it's empty while its hidden folders are read`() {
      let deep = dots.appendingPathComponent(".deep", isDirectory: true)
      let unread = tree.replacingContents(of: dots, with: .items([folder(deep)]))

      #expect(names(in: unread, expanded: [dots], showingHidden: true) == [".drafts", ".git", "Dots", ".env", "plan.md"])
    }

    /// Or the page of a hidden note deleted from the disk would stay blank.
    @Test
    func `the folders above the selection are read though they're hidden`() {
      let state = WindowState(selection: drafts.appendingPathComponent("idea.md"))

      #expect(Outline.foldersToLoad(state: state, tree: draftsUnread) == [drafts])
    }

    @Test
    func `a folder above the selection that's to be read anyway is read once`() {
      let state = WindowState(selection: drafts.appendingPathComponent("idea.md"), showsHiddenItems: true)

      #expect(Outline.foldersToLoad(state: state, tree: draftsUnread) == [drafts])
    }

    // MARK: Private

    private let drafts = notes.appendingPathComponent(".drafts", isDirectory: true)
    private let dots = notes.appendingPathComponent("Dots", isDirectory: true)
    private let git = notes.appendingPathComponent(".git", isDirectory: true)
    private let env = notes.appendingPathComponent(".env")

    private var draftsUnread: FolderTree {
      FolderTree(root: notes)
        .replacingContents(of: notes, with: .items([folder(drafts), folder(git), folder(dots), file(env), file(plan)]))
        .replacingContents(of: git, with: .closed)
        .replacingContents(of: dots, with: .items([file(dots.appendingPathComponent(".keep"))]))
    }

    private var tree: FolderTree {
      draftsUnread.replacingContents(of: drafts, with: .items([file(drafts.appendingPathComponent("idea.md"))]))
    }

    private func marker(of folder: URL, showingHidden: Bool) -> OutlineRow.Marker? {
      Outline.rows(tree: tree, expanded: [], showingHidden: showingHidden).first { $0.item?.url == folder }?.marker
    }

    private func names(in tree: FolderTree? = nil, expanded: Set<URL> = [], showingHidden: Bool) -> [String] {
      Outline.rows(tree: tree ?? self.tree, expanded: expanded, showingHidden: showingHidden).compactMap(\.item?.name)
    }

  }

  /// `/notes` holds `.git/` between `.a/` and `plan.md`.
  struct GitsOwn {

    // MARK: Internal

    @Test
    func `git's folder is marked closed`() {
      #expect(rows.first { $0.item?.url == git }?.marker == .closed)
    }

    @Test
    func `git's file, as in a worktree, is marked closed`() {
      let tree = FolderTree(root: notes).replacingContents(of: notes, with: .items([file(git)]))

      #expect(Outline.rows(tree: tree, expanded: [], showingHidden: true).last?.marker == .closed)
    }

    @Test(arguments: [false, true])
    func `clicking git's folder changes nothing`(holdingCommand: Bool) throws {
      let row = try #require(rows.first { $0.item?.url == git })
      let state = WindowState(selection: plan)

      #expect(Outline.clicked(row, state: state, holdingCommand: holdingCommand) == state)
    }

    @Test
    func `down passes over git's folder`() {
      #expect(Outline.key(.down, state: WindowState(selection: first), rows: rows).selection == plan)
    }

    @Test
    func `up passes over git's folder`() {
      #expect(Outline.key(.up, state: WindowState(selection: plan), rows: rows).selection == first)
    }

    @Test
    func `down stays on the last item before git's when nothing comes after`() {
      let rows = Array(rows.dropLast())

      #expect(Outline.key(.down, state: WindowState(selection: first), rows: rows).selection == first)
    }

    @Test
    func `a window opened on git's folder lists nothing`() {
      let tree = FolderTree(root: git).replacingContents(of: git, with: .closed)

      #expect(Outline.rows(tree: tree, expanded: [], showingHidden: true).isEmpty)
    }

    // MARK: Private

    private let first = notes.appendingPathComponent(".a", isDirectory: true)
    private let git = notes.appendingPathComponent(".git", isDirectory: true)

    private var rows: [OutlineRow] {
      let tree = FolderTree(root: notes)
        .replacingContents(of: notes, with: .items([folder(first), folder(git), file(plan)]))
        .replacingContents(of: first, with: .items([]))
        .replacingContents(of: git, with: .closed)

      return Outline.rows(tree: tree, expanded: [], showingHidden: true)
    }

  }

  // MARK: Private

  private static let notes = URL(fileURLWithPath: "/notes", isDirectory: true)
  private static let projects = notes.appendingPathComponent("Projects", isDirectory: true)
  private static let deeper = projects.appendingPathComponent("Deeper", isDirectory: true)
  private static let deeperNote = deeper.appendingPathComponent("note.md")
  private static let empty = notes.appendingPathComponent("Empty", isDirectory: true)
  private static let plan = notes.appendingPathComponent("plan.md")
  private static let folderRow = OutlineRow(folder: notes)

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

  private static func toggling(_ url: URL, in state: WindowState) -> WindowState {
    Outline.toggled(row(url, expanded: state.expanded), state: state)
  }

  /// The names on the rows directly under `parent` (nil: the top level); the folder row by its folder's name.
  private static func children(of parent: URL?, expanded: Set<URL>) -> [String] {
    let rows = Outline.rows(tree: tree, expanded: expanded)
    let parentRow = parent.map { row($0, expanded: expanded) }
    return Outline.children(of: parentRow, in: rows).map { $0.item?.name ?? notes.lastPathComponent }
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
