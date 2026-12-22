import Foundation

/// What one folder window remembers: the selection, open folders, the sidebar's shape and the
/// place in the page.
public struct WindowState: Codable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(
    selection: URL? = nil,
    expanded: Set<URL> = [],
    sidebarWidth: Double = Self.defaultSidebarWidth,
    isSidebarVisible: Bool = true,
    place: PagePlace? = nil,
  ) {
    self.selection = selection
    self.expanded = expanded
    self.sidebarWidth = sidebarWidth
    self.isSidebarVisible = isSidebarVisible
    self.place = place
  }

  // MARK: Public

  public static let defaultSidebarWidth = 240.0

  /// Nil shows the top folder (spec clarification 2).
  public var selection: URL?
  public var expanded: Set<URL>
  public var sidebarWidth: Double
  public var isSidebarVisible: Bool

  /// How far down the page was scrolled; nil until it has been. Optional so that state stored
  /// before places were remembered still reads.
  public var place: PagePlace?

  /// This state after the tree changed: expanded folders now gone are dropped; the selection
  /// stays even when gone, so the pane can say so (US3.3), and the listed folders holding it are
  /// open, so a selection that comes back shows in the sidebar.
  public func reconciled(with tree: FolderTree) -> WindowState {
    let holdingSelection = selection.map(tree.listedFolders(above:)) ?? []
    var state = self
    state.expanded = expanded.filter { !tree.isGone($0) }.union(holdingSelection)
    return state
  }

}
