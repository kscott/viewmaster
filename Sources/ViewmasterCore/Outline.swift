import Foundation

// MARK: - OutlineKey

/// The arrow keys the sidebar handles (FR-008).
public enum OutlineKey: Equatable, Sendable {
  case up
  case down
  case right
  case left
}

// MARK: - Outline

/// Decides what the sidebar outline shows and what clicks and arrow keys do to it (FR-007, FR-008).
public enum Outline {

  // MARK: Public

  /// The visible rows: the opened folder's own row, then depth-first through expanded folders
  /// that have been read. The top level sits under the folder row, at depth 1, as a sidebar's
  /// rows sit under its section heading. Nothing shows until the opened folder can be listed.
  /// Hidden items are left out unless the window shows them.
  public static func rows(tree: FolderTree, expanded: Set<URL>, showingHidden: Bool = false) -> [OutlineRow] {
    let below = rows(in: tree.root, depth: 1, tree: tree, expanded: expanded, showingHidden: showingHidden)
    return below.isEmpty ? [] : [OutlineRow(folder: tree.root)] + below
  }

  /// A click selects the row's item; on a folder that opens it also expands it, or collapses it
  /// when it was already selected and expanded. The folder row selects nothing, so the folder's
  /// page shows. ⌘-click on the selected item deselects it, as in Finder; on the folder row,
  /// which can't be deselected, it does nothing; elsewhere it's a plain click. A row that can't be
  /// selected is left alone.
  public static func clicked(_ row: OutlineRow, state: WindowState, holdingCommand: Bool = false) -> WindowState {
    guard row.canSelect else {
      return state
    }

    var next = state

    if row.isFolderRow, !holdingCommand {
      next.selection = nil
      return next
    }

    guard let item = row.item else {
      return state
    }

    if holdingCommand, state.selection == item.url {
      next.selection = nil
      return next
    }

    next.selection = item.url

    guard row.canExpand else {
      return next
    }

    if state.selection == item.url, state.expanded.contains(item.url) {
      next.expanded.remove(item.url)
    } else {
      next.expanded.insert(item.url)
    }

    return next
  }

  /// A click on a folder's disclosure: opens or closes it in the sidebar; the selection, and so
  /// the page, stays (FR-004). A row that doesn't open is left alone.
  public static func toggled(_ row: OutlineRow, state: WindowState) -> WindowState {
    guard row.canExpand, let url = row.item?.url else {
      return state
    }

    var next = state
    if state.expanded.contains(url) {
      next.expanded.remove(url)
    } else {
      next.expanded.insert(url)
    }

    return next
  }

  /// Up and down move the selection, reaching the folder row above the tree; right expands a
  /// folder; left collapses it, or else selects what holds the selection: its folder, or the
  /// folder row for the top level. A selection that isn't on view moves to the first or last row.
  /// Rows that can't be selected are passed over.
  public static func key(_ key: OutlineKey, state: WindowState, rows: [OutlineRow]) -> WindowState {
    let selectable = rows.filter(\.canSelect)
    guard !selectable.isEmpty else {
      return state
    }

    let index = selectable.firstIndex { $0.item?.url == state.selection }
    switch key {
    case .up:
      return selecting(selectable[index.map { max($0 - 1, 0) } ?? selectable.count - 1], in: state)
    case .down:
      return selecting(selectable[index.map { min($0 + 1, selectable.count - 1) } ?? 0], in: state)
    case .right:
      return index.map { expanding(selectable[$0], in: state) } ?? state
    case .left:
      return index.map { collapsingOrLeaving($0, of: selectable, in: state) } ?? state
    }
  }

  /// The rows directly under `parent`, in order, for the sidebar's outline view: for nil, the
  /// folder row; for it or an open folder, its own items; otherwise none.
  public static func children(of parent: OutlineRow?, in rows: [OutlineRow]) -> [OutlineRow] {
    guard let parent else {
      return rows.filter { $0.depth == 0 }
    }

    guard parent.isExpanded, let index = rows.firstIndex(of: parent) else {
      return []
    }

    return rows[(index + 1)...]
      .prefix { $0.depth > parent.depth }
      .filter { $0.depth == parent.depth + 1 }
  }

  /// Folders to read next: the opened folder and every folder on view, or, once read, their
  /// subfolders. Two levels ahead, so a folder opens at once with its chevrons already right. Then the
  /// folders above the selection, though the sidebar may hide them: only a read can tell it's gone.
  public static func foldersToLoad(state: WindowState, tree: FolderTree) -> [URL] {
    let showingHidden = state.showsHiddenItems
    let onView = rows(tree: tree, expanded: state.expanded, showingHidden: showingHidden)
      .compactMap { $0.item?.isFolder == true ? $0.item?.url : nil }

    let next = ([tree.root] + onView).flatMap { unread(in: $0, tree: tree, showingHidden: showingHidden) }
    let aboveSelection = state.selection.map(tree.listedFolders(above:)) ?? []
    return next + aboveSelection.filter { tree.contents(of: $0) == nil && !next.contains($0) }
  }

  // MARK: Private

  /// `folder` itself if it hasn't been read; otherwise its listed subfolders that haven't.
  private static func unread(in folder: URL, tree: FolderTree, showingHidden: Bool) -> [URL] {
    guard let contents = tree.contents(of: folder) else {
      return [folder]
    }

    return FolderListing.listed(contents.items, showingHidden: showingHidden)
      .filter { isUnread($0, in: tree) }
      .map(\.url)
  }

  private static func isUnread(_ item: FolderItem, in tree: FolderTree) -> Bool {
    item.isFolder && tree.contents(of: item.url) == nil
  }

  /// A folder's items show only once it and each of its listed subfolders have been read, so every
  /// chevron is right when it's first drawn and none appears or disappears afterward. While only
  /// hidden ones are still unread, the rest show without them, so the sidebar never empties when
  /// hidden items are first shown. Nil when nothing can show.
  private static func itemsReady(in folder: URL, tree: FolderTree, showingHidden: Bool) -> [FolderItem]? {
    guard case .items(let items) = tree.contents(of: folder) else {
      return nil
    }

    return [showingHidden, false].lazy
      .map { FolderListing.listed(items, showingHidden: $0) }
      .first { listed in !listed.contains { isUnread($0, in: tree) } }
  }

  /// Subfolders with nothing listed don't open, so only the opened folder ever says it's empty. One
  /// that's gone or can't be read leaves the sidebar empty and the pane says why (Ken, 2026-12-02).
  private static func rows(
    in folder: URL,
    depth: Int,
    tree: FolderTree,
    expanded: Set<URL>,
    showingHidden: Bool,
  ) -> [OutlineRow] {
    guard let items = itemsReady(in: folder, tree: tree, showingHidden: showingHidden) else {
      return []
    }

    if items.isEmpty, folder == tree.root {
      return [OutlineRow(note: "Empty folder", in: folder, depth: depth)]
    }

    return items.flatMap { item in
      let marker = marker(for: item, tree: tree, showingHidden: showingHidden)
      let isExpanded = marker == .chevron && expanded.contains(item.url)
      let row = OutlineRow(item: item, depth: depth, isExpanded: isExpanded, marker: marker)
      return [row] + (
        isExpanded
          ? rows(in: item.url, depth: depth + 1, tree: tree, expanded: expanded, showingHidden: showingHidden)
          : []
      )
    }
  }

  /// A chevron only for a folder with something listed in it; a folder that can't be listed says so.
  private static func marker(for item: FolderItem, tree: FolderTree, showingHidden: Bool) -> OutlineRow.Marker {
    // In a worktree or a submodule `.git` is a file.
    if item.isGitFile {
      return .closed
    }

    // Rows show only once every subfolder has been read, so a folder's contents are known here.
    guard item.isFolder, let contents = tree.contents(of: item.url) else {
      return .none
    }

    switch contents {
    case .items(let items):
      return FolderListing.listed(items, showingHidden: showingHidden).isEmpty ? .none : .chevron
    case .unreadable:
      return .cannotRead
    case .loop(let ancestorName):
      return .loop(targetName: ancestorName)
    case .closed:
      return .closed
    }
  }

  private static func selecting(_ row: OutlineRow, in state: WindowState) -> WindowState {
    var next = state
    next.selection = row.item?.url
    return next
  }

  private static func expanding(_ row: OutlineRow, in state: WindowState) -> WindowState {
    guard row.canExpand, let url = row.item?.url else {
      return state
    }

    var next = state
    next.expanded.insert(url)
    return next
  }

  /// Collapses the selected folder if it's open; otherwise selects the folder above it, or the
  /// folder row for the top level. The folder row itself stays.
  private static func collapsingOrLeaving(_ index: Int, of selectable: [OutlineRow], in state: WindowState) -> WindowState {
    let row = selectable[index]
    if row.isExpanded, let url = row.item?.url {
      var next = state
      next.expanded.remove(url)
      return next
    }

    let above = selectable[..<index]
    let parent = above.last { $0.depth < row.depth }
    return parent.map { selecting($0, in: state) } ?? state
  }

}
