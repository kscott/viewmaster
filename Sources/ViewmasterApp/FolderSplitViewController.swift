import AppKit
import SwiftUI
import ViewmasterCore

// MARK: - FolderSplitViewController

/// One folder window's content: AppKit's sidebar split, with the outline beside the pane, setting
/// and reporting the sidebar's width and visibility so the window can remember them (FR-004).
@MainActor
final class FolderSplitViewController: NSSplitViewController {

  // MARK: Lifecycle

  init(model: FolderWindowModel) {
    self.model = model
    findBar = FindBarController(finder: model.finder)
    super.init(nibName: nil, bundle: nil)
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) {
    nil
  }

  // MARK: Internal

  override func viewDidLoad() {
    super.viewDidLoad()

    let sidebar = NSSplitViewItem(sidebarWithViewController: SidebarOutlineController(model: model, theme: .github))
    sidebar.minimumThickness = Self.minimumSidebarWidth
    sidebar.canCollapse = true
    sidebar.isCollapsed = !model.state.isSidebarVisible

    let pane = NSSplitViewItem(viewController: Self.hosting(PaneColumn(model: model)))
    pane.minimumThickness = Self.minimumPaneWidth
    pane.addTopAlignedAccessoryViewController(findBar)
    connectFindBar()

    addSplitViewItem(sidebar)
    addSplitViewItem(pane)
    sidebarItem = sidebar

    collapseObservation = sidebar.observe(\.isCollapsed) { [weak self] item, _ in
      let isVisible = !item.isCollapsed
      MainActor.assumeIsolated { self?.model.didSetSidebarVisible(isVisible) }
    }
  }

  /// The remembered width is set once, before the window first shows.
  override func viewWillAppear() {
    super.viewWillAppear()

    guard !hasSetWidth else {
      return
    }

    hasSetWidth = true

    if model.state.isSidebarVisible {
      view.layoutSubtreeIfNeeded()
      splitView.setPosition(model.state.sidebarWidth, ofDividerAt: 0)
    }
  }

  /// Entering or leaving full screen changes the title bar's height.
  override func viewDidLayout() {
    super.viewDidLayout()
    placePage()
  }

  /// Ken's drags, recorded as the sidebar's own width: the measure `setPosition` sets.
  /// Narrower than the minimum is the sidebar sliding in, not a width he chose.
  override func splitViewDidResizeSubviews(_ notification: Notification) {
    super.splitViewDidResizeSubviews(notification)

    guard hasSetWidth, let sidebarItem, !sidebarItem.isCollapsed else {
      return
    }

    let width = sidebarItem.viewController.view.frame.width
    if width >= Self.minimumSidebarWidth {
      model.didResizeSidebar(to: width)
    }
  }

  // MARK: Private

  private static let minimumSidebarWidth = 180.0
  private static let minimumPaneWidth = 400.0

  private let model: FolderWindowModel
  private let findBar: FindBarController
  private var sidebarItem: NSSplitViewItem?
  private var collapseObservation: NSKeyValueObservation?
  private var hasSetWidth = false

  /// SwiftUI in a plain view controller, sized by the split rather than by its content.
  private static func hosting(_ view: some View) -> NSViewController {
    let hosting = FirstClickHostingView(rootView: view)
    hosting.sizingOptions = []

    let controller = NSViewController()
    controller.view = hosting
    return controller
  }

  private func connectFindBar() {
    let finder = model.finder

    findBar.didLayout = { [weak self] in self?.placePage() }
    finder.didOpen = { [weak self] in self?.findBar.focus() }

    finder.didClose = { [weak self] in
      guard let self else { return }

      if findBar.hasFocus {
        view.window?.makeFirstResponder(finder.script.page)
      }

      findBar.isHidden = true
      placePage()
    }
  }

  /// Starts the page below the find bar, measured from where the bar really ends (research R3),
  /// or below the title bar while it's closed. Until the bar first opens, WebKit does that itself.
  private func placePage() {
    guard let page = model.finder.script.page, let window = view.window else {
      return
    }

    guard model.finder.isOpen || page.obscuredContentInsets.top > 0 else {
      return
    }

    let titleBarEnd = window.contentLayoutRect.maxY
    let bar = findBar.view.convert(findBar.view.bounds, to: nil)

    // As much space below the bar's controls as AppKit leaves above them.
    let coveredTo =
      if model.finder.isOpen {
        bar.minY - (titleBarEnd - bar.maxY)
      } else {
        titleBarEnd
      }

    let top = max(0, page.convert(page.bounds, to: nil).maxY - coveredTo)
    if page.obscuredContentInsets.top != top {
      page.obscuredContentInsets.top = top
    }
  }

}

// MARK: - PaneColumn

/// The pane column: whatever Core decided the pane shows.
private struct PaneColumn: View {
  let model: FolderWindowModel

  var body: some View {
    PaneView(
      content: model.content,
      documentID: model.documentID,
      startingOffset: model.startingOffset,
      textSize: model.textSize,
      didScroll: model.didScroll,
      finder: model.finder,
    )
  }
}
