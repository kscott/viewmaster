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

  /// Room above the page for the arrows, the title and the find bar. Any narrower and the toolbar moves
  /// the bar to its overflow menu, where Find can't be typed in.
  private static let minimumPaneWidth = 560.0

  private let model: FolderWindowModel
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

}

// MARK: - PaneColumn

/// The pane column: whatever Core decided the pane shows, over the status bar.
private struct PaneColumn: View {
  let model: FolderWindowModel

  var body: some View {
    VStack(spacing: 0) {
      PaneView(
        content: model.content,
        documentID: model.documentID,
        textSize: model.textSize,
        didScroll: model.didScroll,
        finder: model.finder,
        navigator: model.navigator,
      )
      .frame(maxWidth: .infinity, maxHeight: .infinity)

      StatusBar(navigator: model.navigator)
    }
  }
}
