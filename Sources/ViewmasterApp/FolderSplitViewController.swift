import AppKit
import SwiftUI
import ViewmasterCore

// MARK: - FolderSplitViewController

/// One folder window's content: AppKit's sidebar split, with the outline beside the pane, setting
/// and reporting the sidebar's width and visibility so the window can remember them (FR-004).
@MainActor
final class FolderSplitViewController: NSSplitViewController {

  // MARK: Lifecycle

  /// `defaults` is where the app keeps its settings, which bars show among them.
  init(model: FolderWindowModel, defaults: UserDefaults) {
    self.model = model
    self.defaults = defaults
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

    let pathBar = Self.accessory(
      PathBar(navigator: model.navigator, finder: model.finder, theme: .github).defaultAppStorage(defaults)
    )

    let statusBar = Self.accessory(StatusBar(navigator: model.navigator, finder: model.finder, theme: .github))

    let column = PaneColumn(model: model) { [weak pathBar, weak statusBar] bar, isVisible in
      switch bar {
      case .path: pathBar?.isHidden = !isVisible
      case .status: statusBar?.isHidden = !isVisible
      }
    }

    let pane = NSSplitViewItem(viewController: Self.hosting(column.defaultAppStorage(defaults)))
    pane.minimumThickness = Self.minimumPaneWidth
    pane.bottomAlignedAccessoryViewControllers = [statusBar, pathBar]

    addSplitViewItem(sidebar)
    addSplitViewItem(pane)
    sidebarItem = sidebar

    model.toggleSidebar = { [weak self] in self?.toggleSidebar(nil) }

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

  /// Ken's drags, recorded as the divider's place: the measure `setPosition` sets. The sidebar's own view
  /// can be narrower (by 8 points on macOS 26), so its width would shrink with each launch.
  /// Narrower than the minimum is the sidebar sliding in, not a width he chose.
  override func splitViewDidResizeSubviews(_ notification: Notification) {
    super.splitViewDidResizeSubviews(notification)

    guard hasSetWidth, sidebarItem?.isCollapsed == false else {
      return
    }

    if let width = splitView.arrangedSubviews.first?.frame.maxX, width >= Self.minimumSidebarWidth {
      model.didResizeSidebar(to: width)
    }
  }

  // MARK: Private

  private static let minimumSidebarWidth = 180.0

  /// Room for the arrows and the title above the page, and for the find bar and a link's address below it.
  private static let minimumPaneWidth = 560.0

  private let model: FolderWindowModel
  private let defaults: UserDefaults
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

  /// A bar for the bottom of the pane, which the page runs under.
  private static func accessory(_ bar: some View) -> NSSplitViewItemAccessoryViewController {
    let accessory = NSSplitViewItemAccessoryViewController()
    accessory.view = FirstClickHostingView(rootView: bar)
    accessory.automaticallyAppliesContentInsets = false
    return accessory
  }

}

// MARK: - PaneColumn

/// The pane column: whatever Core decided the pane shows, running under the path bar and status bar.
/// It says when each comes and goes, since a hidden bar can't be counted on to.
private struct PaneColumn: View {

  // MARK: Internal

  let model: FolderWindowModel
  let didShow: (_ bar: BottomBar, _ isVisible: Bool) -> Void

  var body: some View {
    PaneView(
      content: model.content,
      theme: .github,
      documentID: model.documentID,
      textSize: model.textSize,
      zoom: model.zoom,
      pageZoom: model.pageZoom,
      didScroll: model.didScroll,
      loader: model.loader,
      finder: model.finder,
      navigator: model.navigator,
    )
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .onChange(of: isPathBarVisible && model.folder != nil, initial: true) { _, isVisible in
      didShow(.path, isVisible)
    }
    .onChange(of: isStatusBarShown && model.folder != nil, initial: true) { _, isVisible in
      didShow(.status, isVisible)
    }
  }

  // MARK: Private

  @AppStorage(BottomBar.path.visibleKey) private var isPathBarVisible = true
  @AppStorage(BottomBar.status.visibleKey) private var isStatusBarVisible = true

  private var isStatusBarShown: Bool {
    StatusBar.isShown(isChosen: isStatusBarVisible, finder: model.finder)
  }

}
