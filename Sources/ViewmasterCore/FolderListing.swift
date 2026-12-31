import Foundation

/// Decides the order of a folder's items, and which of them a window lists (FR-005, FR-006; spec 010).
public enum FolderListing {

  // MARK: Public

  /// Everything in the folder: subfolders first, then files, each in Finder's name order.
  public static func items(from entries: [FolderEntry]) -> [FolderItem] {
    let items = entries.map(FolderItem.init(entry:))
    let folders = items.filter(\.isFolder).sorted(by: finderOrder)
    let files = items.filter { !$0.isFolder }.sorted(by: finderOrder)
    return folders + files
  }

  /// The ones a window lists, which leaves hidden ones out unless it shows them.
  public static func listed(_ items: [FolderItem], showingHidden: Bool) -> [FolderItem] {
    items.filter { showingHidden || !$0.isHidden }
  }

  // MARK: Private

  private static func finderOrder(_ lhs: FolderItem, _ rhs: FolderItem) -> Bool {
    lhs.name.localizedStandardCompare(rhs.name) == .orderedAscending
  }

}
