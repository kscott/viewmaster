import Foundation

/// What one folder window remembers: the selection, open folders, the sidebar's shape, and the
/// place in the page and its text size.
public struct WindowState: Codable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(
    selection: URL? = nil,
    expanded: Set<URL> = [],
    sidebarWidth: Double = Self.defaultSidebarWidth,
    isSidebarVisible: Bool = true,
    place: PagePlace? = nil,
    textSize: TextSize? = nil,
  ) {
    self.selection = selection
    self.expanded = expanded
    self.sidebarWidth = sidebarWidth
    self.isSidebarVisible = isSidebarVisible
    self.place = place
    self.textSize = textSize
  }

  // MARK: Public

  public static let defaultSidebarWidth = 240.0

  public var expanded: Set<URL>
  public var sidebarWidth: Double
  public var isSidebarVisible: Bool

  /// How far down the page was scrolled; nil until it has been. Optional so that state stored
  /// before places were remembered still reads.
  public var place: PagePlace?

  /// How big the page's text is; nil is the normal size. Optional so that state stored before sizes
  /// were remembered still reads.
  public var textSize: TextSize?

  /// Nil shows the top folder (spec clarification 2). The place and the text size belong to the
  /// page being left, so the next one starts at its top, at the normal size (spec 005, FR-005).
  public var selection: URL? {
    didSet {
      if selection != oldValue {
        place = nil
        textSize = nil
      }
    }
  }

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
