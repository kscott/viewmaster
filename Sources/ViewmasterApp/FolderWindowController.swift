import AppKit
import SwiftUI
import ViewmasterCore

/// One folder window: an `NSWindow` hosting `FolderWindow`, titled with its folder (research R8).
@MainActor
final class FolderWindowController: NSWindowController, NSWindowDelegate {

  // MARK: Lifecycle

  init(model: FolderWindowModel, onClose: @escaping (FolderWindowController) -> Void) {
    self.model = model
    self.onClose = onClose
    rememberedSidebarWidth = model.state.sidebarWidth

    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 1000, height: 700),
      styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
      backing: .buffered,
      defer: false,
    )

    let hosting = FirstClickHostingView(rootView: FolderWindow(model: model))
    hosting.sceneBridgingOptions = [.toolbars]
    window.contentView = hosting
    window.center()
    super.init(window: window)
    window.delegate = self
    showFolder()
  }

  @available(*, unavailable)
  required init?(coder _: NSCoder) {
    nil
  }

  // MARK: Internal

  let model: FolderWindowModel

  var isEmpty: Bool {
    model.folder == nil
  }

  /// Shows `folder` in this window: used to fill the empty window.
  func open(_ folder: URL) {
    model.open(folder)
    showFolder()
  }

  func windowWillClose(_: Notification) {
    onClose(self)
  }

  override func showWindow(_ sender: Any?) {
    super.showWindow(sender)
    restoreSidebarWidth()
  }

  // MARK: Private

  private let onClose: (FolderWindowController) -> Void

  /// The width to restore, kept before the first layout can report another one.
  private let rememberedSidebarWidth: Double

  /// The `NSSplitView` behind SwiftUI's split view, the first one found under `view`.
  private static func splitView(in view: NSView) -> NSSplitView? {
    if let split = view as? NSSplitView {
      return split
    }

    return view.subviews.lazy.compactMap(splitView(in:)).first
  }

  /// SwiftUI's split view ignores the ideal sidebar width when hosted in an `NSWindow`, so the
  /// remembered width is set on its divider once the window is laid out. From then on the
  /// divider's position is what's remembered: the same measure that's set, so it doesn't drift.
  private func restoreSidebarWidth() {
    guard let window, let content = window.contentView else {
      return
    }

    window.layoutIfNeeded()

    guard let split = Self.splitView(in: content) else {
      return
    }

    if model.state.isSidebarVisible {
      split.setPosition(rememberedSidebarWidth, ofDividerAt: 0)
    }

    NotificationCenter.default.addObserver(
      self,
      selector: #selector(splitViewDidResize(_:)),
      name: NSSplitView.didResizeSubviewsNotification,
      object: split,
    )
  }

  /// Narrower than the minimum is the sidebar mid-slide or collapsed, not a width Ken chose.
  @objc
  private func splitViewDidResize(_ notification: Notification) {
    guard
      let split = notification.object as? NSSplitView,
      let sidebar = split.subviews.first,
      !split.isSubviewCollapsed(sidebar),
      sidebar.frame.width >= FolderWindow.minimumSidebarWidth
    else {
      return
    }

    model.didResizeSidebar(to: sidebar.frame.width)
  }

  private func showFolder() {
    guard let window else { return }
    window.title = model.title
    window.representedURL = model.folder

    if let folder = model.folder {
      window.setFrameAutosaveName("Viewmaster \(folder.path)")
    }
  }

}
