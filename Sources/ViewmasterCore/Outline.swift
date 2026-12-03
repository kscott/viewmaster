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

  /// A click selects the item; on a folder it also expands it, or collapses it when it was
  /// already selected and expanded.
  public static func clicked(_ item: FolderItem, state: WindowState) -> WindowState {
    var next = state
    next.selection = item.url

    guard item.isFolder else {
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

  /// Folders that should be read now: the opened folder, then expanded folders on view not yet read.
  public static func foldersToLoad(state: WindowState, tree: FolderTree) -> [URL] {
    let root = tree.contents(of: tree.root) == nil ? [tree.root] : []

    let expanded = rows(tree: tree, expanded: state.expanded).compactMap { row -> URL? in
      guard row.isExpanded, let url = row.item?.url, tree.contents(of: url) == nil else {
        return nil
      }

      return url
    }

    return root + expanded
  }

  // MARK: Private

  private static func rows(in folder: URL, depth: Int, tree: FolderTree, expanded: Set<URL>) -> [OutlineRow] {
    guard let contents = tree.contents(of: folder) else {
      return []
    }

    if let note = contents.note {
      return [OutlineRow(note: note, in: folder, depth: depth)]
    }

    return contents.items.flatMap { item in
      let isExpanded = item.isFolder && expanded.contains(item.url)
      let row = OutlineRow(item: item, depth: depth, isExpanded: isExpanded)
      let children = isExpanded ? rows(in: item.url, depth: depth + 1, tree: tree, expanded: expanded) : []
      return [row] + children
    }
  }

  private static func selecting(_ row: OutlineRow, in state: WindowState) -> WindowState {
    var next = state
    next.selection = row.item?.url
    return next
  }

  private static func expanding(_ row: OutlineRow, in state: WindowState) -> WindowState {
    guard let item = row.item, item.isFolder else {
      return state
    }

    var next = state
    next.expanded.insert(item.url)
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
