import Foundation

/// What one folder window remembers: the selection, open folders, the sidebar's shape, and the
/// place in the page and its text size or zoom.
public struct WindowState: Codable, Equatable, Sendable {

  // MARK: Lifecycle

  public init(
    selection: URL? = nil,
    expanded: Set<URL> = [],
    sidebarWidth: Double = Self.defaultSidebarWidth,
    isSidebarVisible: Bool = true,
    place: PagePlace? = nil,
    textSize: TextSize? = nil,
    zoom: Zoom? = nil,
    pageZoom: TextSize? = nil,
    showsHiddenItems: Bool = false,
    showsThumbnails: Bool = false,
  ) {
    self.selection = selection
    self.expanded = expanded
    self.sidebarWidth = sidebarWidth
    self.isSidebarVisible = isSidebarVisible
    self.place = place
    self.textSize = textSize
    self.zoom = zoom
    self.pageZoom = pageZoom
    self.showsHiddenItems = showsHiddenItems
    self.showsThumbnails = showsThumbnails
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

  /// How large the picture or PDF showing is drawn; nil is as it opens. Apart from the text size, so an SVG's
  /// zoom doesn't change its source's text. Optional so that state stored before zooms still reads.
  public var zoom: Zoom?

  /// How far the HTML page showing is zoomed; nil is not at all. Apart from the text size, which its
  /// source has. Optional so that state stored before HTML pages showed still reads.
  public var pageZoom: TextSize?

  /// Whether the sidebar lists items whose names start with a dot (spec 010).
  public var showsHiddenItems: Bool {
    get { hiddenItemsShown == true }
    set { hiddenItemsShown = newValue ? true : nil }
  }

  /// Whether a strip of page thumbnails shows beside the PDF showing (spec 012, FR-008).
  public var showsThumbnails: Bool {
    get { thumbnailsShown == true }
    set { thumbnailsShown = newValue ? true : nil }
  }

  /// Nil shows the top folder (spec clarification 2). The place, the text size, the zooms and the thumbnails belong
  /// to the page being left, so the next one starts at its top, at the normal size, without them (spec 005, FR-005).
  public var selection: URL? {
    didSet {
      if selection != oldValue {
        place = nil
        textSize = nil
        zoom = nil
        pageZoom = nil
        showsThumbnails = false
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

  // MARK: Private

  /// As stored: there only when hidden items show, so that state stored before this still reads.
  private var hiddenItemsShown: Bool?

  /// Stored the same way, and for the same reason.
  private var thumbnailsShown: Bool?

}
