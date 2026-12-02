import Foundation

/// Decides which of a folder's entries the sidebar lists, and in what order (FR-005, FR-006).
public enum FolderListing {
  /// Hidden names dropped; subfolders first, then files, each in Finder's name order.
  public static func items(from entries: [FolderEntry]) -> [FolderItem] {
    let visible = entries
      .filter { !$0.name.hasPrefix(".") }
      .map(FolderItem.init(entry:))

    let folders = visible.filter(\.isFolder).sorted(by: finderOrder)
    let files = visible.filter { !$0.isFolder }.sorted(by: finderOrder)
    return folders + files
  }

  // MARK: Private

  private static func finderOrder(_ lhs: FolderItem, _ rhs: FolderItem) -> Bool {
    lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
  }
}
