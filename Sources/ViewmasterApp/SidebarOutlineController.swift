import AppKit
import Observation
import ViewmasterCore

// MARK: - SidebarOutlineController

/// The sidebar: AppKit's source-list outline on the system's glass. It draws Core's rows and
/// hands clicks, disclosure and arrow keys back to the model, then shows what Core answered
/// (research R1).
@MainActor
final class SidebarOutlineController: NSViewController, NSOutlineViewDataSource, NSOutlineViewDelegate {

  // MARK: Lifecycle

  init(model: FolderWindowModel, theme: Theme) {
    self.model = model
    self.theme = theme
    super.init(nibName: nil, bundle: nil)
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) {
    nil
  }

  // MARK: Internal

  override func loadView() {
    let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("Name"))
    column.resizingMask = .autoresizingMask
    outline.addTableColumn(column)
    outline.outlineTableColumn = column
    outline.headerView = nil
    outline.style = .sourceList
    outline.rowSizeStyle = .default

    // The heading scrolls with the tree, as Mail's do. Pinned, it stretched the title bar's area
    // down past it, so the sidebar's line sat lower than the page's.
    outline.floatsGroupRows = false
    outline.backgroundColor = .clear
    outline.columnAutoresizingStyle = .firstColumnOnlyAutoresizingStyle
    outline.dataSource = self
    outline.delegate = self
    outline.target = self
    outline.action = #selector(didClickRow)
    outline.didPress = { [weak self] key in self?.model.didPress(key) }

    let scroll = NSScrollView()
    scroll.documentView = outline
    scroll.drawsBackground = false
    scroll.hasVerticalScroller = true
    scroll.autohidesScrollers = true

    view = scroll
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    showModel()

    // The accent changing in System Settings: the icons take the new color.
    NotificationCenter.default.addObserver(
      self,
      selector: #selector(systemColorsDidChange),
      name: NSColor.systemColorsDidChangeNotification,
      object: nil,
    )
  }

  /// Focus starts in the sidebar, so the arrow keys work at once.
  override func viewDidAppear() {
    super.viewDidAppear()

    guard !hasFocused else {
      return
    }

    hasFocused = true
    view.window?.makeFirstResponder(outline)
  }

  func outlineView(_: NSOutlineView, numberOfChildrenOfItem item: Any?) -> Int {
    children(of: item).count
  }

  func outlineView(_: NSOutlineView, child index: Int, ofItem item: Any?) -> Any {
    entry(for: children(of: item)[index])
  }

  func outlineView(_: NSOutlineView, isItemExpandable item: Any) -> Bool {
    row(of: item)?.canHoldRows ?? false
  }

  /// The folder row is the sidebar's section heading, as an account is in Mail; always open, so
  /// without a disclosure.
  func outlineView(_: NSOutlineView, isGroupItem item: Any) -> Bool {
    row(of: item)?.isFolderRow ?? false
  }

  func outlineView(_: NSOutlineView, shouldShowOutlineCellForItem item: Any) -> Bool {
    !(row(of: item)?.isFolderRow ?? false)
  }

  func outlineView(_: NSOutlineView, viewFor _: NSTableColumn?, item: Any) -> NSView? {
    guard let row = row(of: item) else {
      return nil
    }

    let cell = SidebarCellView()
    cell.show(row, accent: .sidebarAccent(theme))
    return cell
  }

  /// The disclosure asks Core, which opens the folder without changing the page; the outline
  /// opens only if Core did.
  func outlineView(_: NSOutlineView, shouldExpandItem item: Any) -> Bool {
    isShowingModel || toggled(item)
  }

  func outlineView(_: NSOutlineView, shouldCollapseItem item: Any) -> Bool {
    isShowingModel || !toggled(item)
  }

  /// Only Core sets the selection; a click proposes, and `didClickRow` asks Core (#21).
  func outlineView(_ outlineView: NSOutlineView, selectionIndexesForProposedSelection proposed: IndexSet) -> IndexSet {
    isShowingModel ? proposed : outlineView.selectedRowIndexes
  }

  // MARK: Private

  private let model: FolderWindowModel
  private let theme: Theme
  private let outline = SidebarOutlineView()

  /// One object per row id, kept across reloads so the outline knows a row as the same item.
  private var entries = [String: Entry]()

  /// Set while the outline is matched to the model, so the delegate lets it through.
  private var isShowingModel = false

  private var shownSelection: URL?
  private var hasFocused = false

  /// How far down the sidebar he's scrolled, to just under the toolbar.
  private var topInView: Double {
    outline.enclosingScrollView.map { $0.contentView.bounds.minY + $0.contentInsets.top } ?? 0
  }

  @objc
  private func didClickRow() {
    let clicked = outline.clickedRow
    guard clicked >= 0, let row = row(of: outline.item(atRow: clicked) as Any) else {
      return
    }

    model.didClick(row, holdingCommand: NSApp.currentEvent?.modifierFlags.contains(.command) ?? false)
  }

  @objc
  private func systemColorsDidChange() {
    showModel()
  }

  /// Draws the model's rows, opens and closes folders to match, and selects what Core selected;
  /// then waits for the next change.
  private func showModel() {
    withObservationTracking {
      isShowingModel = true
      defer { isShowingModel = false }

      let places = placesInView()
      outline.reloadData()
      matchExpansion()
      restore(places)
      matchSelection()
    } onChange: { [weak self] in
      Task { @MainActor in self?.showModel() }
    }
  }

  /// The rows from the top of what he can see down, each with how far below that top it is. The top is
  /// under the toolbar, which the sidebar scrolls behind.
  private func placesInView() -> [(entry: Entry, distance: Double)] {
    let top = topInView
    return (0..<outline.numberOfRows).compactMap { row in
      let bounds = outline.rect(ofRow: row)
      guard bounds.maxY > top, let entry = outline.item(atRow: row) as? Entry else {
        return nil
      }

      return (entry, bounds.minY - top)
    }
  }

  /// Scrolls so that the first of `places` still listed is where it was, though rows above it came or
  /// went (spec 010, FR-006).
  private func restore(_ places: [(entry: Entry, distance: Double)]) {
    guard
      let clip = outline.enclosingScrollView?.contentView,
      let place = places.first(where: { outline.row(forItem: $0.entry) >= 0 })
    else {
      return
    }

    let distance = outline.rect(ofRow: outline.row(forItem: place.entry)).minY - topInView
    guard distance != place.distance else {
      return
    }

    outline.tile()
    var bounds = clip.bounds
    bounds.origin.y += distance - place.distance
    clip.scroll(to: clip.constrainBoundsRect(bounds).origin)
    outline.enclosingScrollView?.reflectScrolledClipView(clip)
  }

  /// Rows come depth-first, so the heading opens before the folders under it.
  private func matchExpansion() {
    for row in model.rows where row.canHoldRows {
      let entry = entry(for: row)
      if row.isExpanded, !outline.isItemExpanded(entry) {
        outline.expandItem(entry)
      } else if !row.isExpanded, outline.isItemExpanded(entry) {
        outline.collapseItem(entry)
      }
    }
  }

  /// The selection's row, scrolled to when it changes; with nothing selected, no row, the heading
  /// included, as in Mail. Git's own is never highlighted, though a file handed in can lead there.
  private func matchSelection() {
    let selection = model.state.selection
    let selected = model.rows.first { selection != nil && $0.item?.url == selection && $0.canSelect }
    let index = selected.map { outline.row(forItem: entry(for: $0)) } ?? -1

    guard index >= 0 else {
      outline.deselectAll(nil)
      return
    }

    outline.selectRowIndexes(IndexSet(integer: index), byExtendingSelection: false)

    if selection != shownSelection {
      shownSelection = selection
      outline.scrollRowToVisible(index)
    }
  }

  /// Tells Core the disclosure was clicked; whether the folder is open after.
  private func toggled(_ item: Any) -> Bool {
    guard let row = row(of: item) else {
      return false
    }

    model.didToggle(row)
    return model.rows.first { $0.id == row.id }?.isExpanded ?? false
  }

  /// The rows directly under `item`, from the model as it is now, which may be ahead of what the
  /// outline last drew.
  private func children(of item: Any?) -> [OutlineRow] {
    guard let item else {
      return Outline.children(of: nil, in: model.rows)
    }

    return row(of: item).map { Outline.children(of: $0, in: model.rows) } ?? []
  }

  private func row(of item: Any) -> OutlineRow? {
    guard let entry = item as? Entry else {
      return nil
    }

    return model.rows.first { $0.id == entry.id }
  }

  private func entry(for row: OutlineRow) -> Entry {
    if let entry = entries[row.id] {
      return entry
    }

    let entry = Entry(id: row.id)
    entries[row.id] = entry
    return entry
  }

}

// MARK: - Entry

/// A row as the outline holds it: an object, as `NSOutlineView` needs, standing for a row id.
private final class Entry: NSObject {

  // MARK: Lifecycle

  init(id: String) {
    self.id = id
  }

  // MARK: Internal

  let id: String

}

// MARK: - SidebarOutlineView

/// The outline with the arrow keys going to Core instead of its own handling, and the first click
/// in an inactive window counting, as it did in the sidebar before.
@MainActor
final class SidebarOutlineView: NSOutlineView {

  // MARK: Internal

  var didPress: ((OutlineKey) -> Void)?

  override func acceptsFirstMouse(for _: NSEvent?) -> Bool {
    true
  }

  override func keyDown(with event: NSEvent) {
    guard let key = Self.arrowKeys[event.keyCode], let didPress else {
      super.keyDown(with: event)
      return
    }

    didPress(key)
  }

  // MARK: Private

  private static let arrowKeys: [UInt16: OutlineKey] = [123: .left, 124: .right, 125: .down, 126: .up]

}
