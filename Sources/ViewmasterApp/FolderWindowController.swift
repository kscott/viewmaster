import AppKit
import SwiftUI
import ViewmasterCore

/// One folder window: an `NSWindow` hosting `FolderWindow`, titled with its folder (research R8).
@MainActor
final class FolderWindowController: NSWindowController, NSWindowDelegate, NSToolbarDelegate {

  // MARK: Lifecycle

  init(model: FolderWindowModel, onClose: @escaping (FolderWindowController) -> Void) {
    self.model = model
    self.onClose = onClose

    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 1000, height: 700),
      styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView],
      backing: .buffered,
      defer: false,
    )

    window.contentViewController = FolderSplitViewController(model: model)
    window.contentMinSize = InitialWindowFrame.minimumSize
    window.toolbarStyle = .unified

    // A folder's first window; a frame saved for the folder replaces it in `showFolder`.
    if let screen = NSScreen.main {
      window.setFrame(InitialWindowFrame.frame(in: screen.visibleFrame), display: false)
    }

    super.init(window: window)

    let toolbar = NSToolbar(identifier: "FolderWindow")
    toolbar.delegate = self
    toolbar.displayMode = .iconOnly
    window.toolbar = toolbar
    window.delegate = self
    showFolder()
    showTitle()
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

  /// The standard Toggle Sidebar button at the sidebar's trailing edge, where macOS 26 puts it
  /// for a SwiftUI split view; the tracking separator keeps it there as the sidebar resizes.
  func toolbarDefaultItemIdentifiers(_: NSToolbar) -> [NSToolbarItem.Identifier] {
    [.flexibleSpace, .toggleSidebar, .sidebarTrackingSeparator]
  }

  func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
    toolbarDefaultItemIdentifiers(toolbar)
  }

  func toolbar(
    _: NSToolbar,
    itemForItemIdentifier _: NSToolbarItem.Identifier,
    willBeInsertedIntoToolbar _: Bool,
  ) -> NSToolbarItem? {
    // Both items are AppKit's own, which it makes without the delegate.
    nil
  }

  // MARK: Private

  private let onClose: (FolderWindowController) -> Void

  private func showFolder() {
    if let folder = model.folder {
      window?.setFrameAutosaveName("Viewmaster \(folder.path)")
    }
  }

  /// Titles the window with the path to what it shows, its proxy icon that item, then waits for
  /// the next change (research R3).
  private func showTitle() {
    withObservationTracking {
      window?.title = model.title
      window?.representedURL = model.proxyItem
    } onChange: { [weak self] in
      Task { @MainActor in self?.showTitle() }
    }
  }

}
