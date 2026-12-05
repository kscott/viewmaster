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

  /// The visible rows: depth-first through expanded folders that have been read.
  public static func rows(tree: FolderTree, expanded: Set<URL>) -> [OutlineRow] {
    rows(in: tree.root, depth: 0, tree: tree, expanded: expanded)
  }

  /// A click selects the row's item; on a folder that opens it also expands it, or collapses it
  /// when it was already selected and expanded. ⌘-click on the selected item deselects it, as in
  /// Finder, so the pane goes back to the opened folder; elsewhere it's a plain click.
  public static func clicked(_ row: OutlineRow, state: WindowState, holdingCommand: Bool = false) -> WindowState {
    guard let item = row.item else {
      return state
    }

    var next = state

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

  /// Up and down move the selection; right expands a folder; left collapses it, or else selects
  /// the folder holding the selection.
  public static func key(_ key: OutlineKey, state: WindowState, rows: [OutlineRow]) -> WindowState {
    let itemRows = rows.filter { $0.item != nil }
    guard !itemRows.isEmpty else {
      return state
    }

    let index = itemRows.firstIndex { $0.item?.url == state.selection }
    switch key {
    case .up:
      return selecting(itemRows[index.map { max($0 - 1, 0) } ?? itemRows.count - 1], in: state)
    case .down:
      return selecting(itemRows[index.map { min($0 + 1, itemRows.count - 1) } ?? 0], in: state)
    case .right:
      return index.map { expanding(itemRows[$0], in: state) } ?? state
    case .left:
      return index.map { collapsingOrLeaving($0, of: itemRows, in: state) } ?? state
    }
  }

  /// Folders to read next: the opened folder and every folder on view, or, once read, their
  /// subfolders. Two levels ahead, so a folder opens at once with its chevrons already right.
  public static func foldersToLoad(state: WindowState, tree: FolderTree) -> [URL] {
    let onView = rows(tree: tree, expanded: state.expanded).compactMap { $0.item?.isFolder == true ? $0.item?.url : nil }
    return ([tree.root] + onView).flatMap { unread(in: $0, tree: tree) }
  }

  // MARK: Private

  /// `folder` itself if it hasn't been read; otherwise its subfolders that haven't.
  private static func unread(in folder: URL, tree: FolderTree) -> [URL] {
    guard let contents = tree.contents(of: folder) else {
      return [folder]
    }

    return contents.items.filter { $0.isFolder && tree.contents(of: $0.url) == nil }.map(\.url)
  }

  /// A folder's items show only once it and each of its subfolders have been read, so every
  /// chevron is right when it's first drawn and none appears or disappears afterward.
  private static func rows(in folder: URL, depth: Int, tree: FolderTree, expanded: Set<URL>) -> [OutlineRow] {
    guard let contents = tree.contents(of: folder), unread(in: folder, tree: tree).isEmpty else {
      return []
    }

    if let note = contents.note {
      return [OutlineRow(note: note, in: folder, depth: depth)]
    }

    return contents.items.flatMap { item in
      let marker = marker(for: item, tree: tree)
      let isExpanded = marker == .chevron && expanded.contains(item.url)
      let row = OutlineRow(item: item, depth: depth, isExpanded: isExpanded, marker: marker)
      let children = isExpanded ? rows(in: item.url, depth: depth + 1, tree: tree, expanded: expanded) : []
      return [row] + children
    }
  }

  /// A chevron only for a folder with something in it; a folder that can't be listed says so.
  private static func marker(for item: FolderItem, tree: FolderTree) -> OutlineRow.Marker {
    // Rows show only once every subfolder has been read, so a folder's contents are known here.
    guard item.isFolder, let contents = tree.contents(of: item.url) else {
      return .none
    }

    switch contents {
    case .items(let items): return items.isEmpty ? .none : .chevron
    case .unreadable: return .cannotRead
    case .loop(let ancestorName): return .loop(targetName: ancestorName)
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

  /// Collapses the selected folder if it's open; otherwise selects the folder above it, if any.
  private static func collapsingOrLeaving(_ index: Int, of itemRows: [OutlineRow], in state: WindowState) -> WindowState {
    let row = itemRows[index]
    if row.isExpanded, let url = row.item?.url {
      var next = state
      next.expanded.remove(url)
      return next
    }

    let parent = itemRows[..<index].last { $0.depth < row.depth }
    return parent.map { selecting($0, in: state) } ?? state
  }

}
